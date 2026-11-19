import 'dart:async';
import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/research_enums.dart';
import '../providers/clock_provider.dart';
import 'glove_protocol.dart';
import 'sensor_reading.dart';
import 'sensor_transport.dart';
import 'serial_transport.dart';
import 'simulated_glove_transport.dart';

enum ConnectionStatus {
  disconnected('Not connected'),
  connecting('Connecting…'),
  connected('Connected'),
  reconnecting('Reconnecting…'),
  error('Connection error');

  const ConnectionStatus(this.label);
  final String label;
}

/// Snapshot of the glove connection shown by the UI. Published at most a
/// few times per second (not per sample).
@immutable
class GloveConnectionState {
  const GloveConnectionState({
    this.status = ConnectionStatus.disconnected,
    this.kind,
    this.origin,
    this.portLabel,
    this.device,
    this.message,
    this.deviceError,
    this.received = 0,
    this.invalid = 0,
    this.textLines = 0,
    this.dropped = 0,
    this.sampleRateHz,
    this.lastReadingAt,
    this.lastInvalidReason,
    this.latest,
  });

  final ConnectionStatus status;
  final TransportKind? kind;
  final DataOrigin? origin;
  final String? portLabel;
  final DeviceInfo? device;

  /// Last connection problem or hint, shown to the user.
  final String? message;

  /// Last error reported by the firmware (e.g. MPU6050 missing).
  final String? deviceError;

  final int received;
  final int invalid;
  final int textLines;

  /// Samples missing according to firmware sequence numbers.
  final int dropped;

  /// Measured from device timestamps over the last ~2 s.
  final double? sampleRateHz;
  final DateTime? lastReadingAt;
  final String? lastInvalidReason;
  final SensorReading? latest;

  bool get isConnected => status == ConnectionStatus.connected;
  bool get isHardware => origin == DataOrigin.hardware;
  bool get isBusy =>
      status == ConnectionStatus.connecting ||
      status == ConnectionStatus.reconnecting;

  /// Valid readings / (valid + invalid + dropped), 0-100.
  double? get qualityPct {
    final total = received + invalid + dropped;
    return total == 0 ? null : received / total * 100;
  }

  /// True when connected but nothing arrived for over a second.
  bool isStale(DateTime now) =>
      isConnected &&
      (lastReadingAt == null ||
          now.difference(lastReadingAt!) > const Duration(seconds: 1));

  GloveConnectionState copyWith({
    ConnectionStatus? status,
    TransportKind? kind,
    DataOrigin? origin,
    String? portLabel,
    DeviceInfo? device,
    String? message,
    bool clearMessage = false,
    String? deviceError,
    int? received,
    int? invalid,
    int? textLines,
    int? dropped,
    double? sampleRateHz,
    DateTime? lastReadingAt,
    String? lastInvalidReason,
    SensorReading? latest,
  }) =>
      GloveConnectionState(
        status: status ?? this.status,
        kind: kind ?? this.kind,
        origin: origin ?? this.origin,
        portLabel: portLabel ?? this.portLabel,
        device: device ?? this.device,
        message: clearMessage ? null : (message ?? this.message),
        deviceError: deviceError ?? this.deviceError,
        received: received ?? this.received,
        invalid: invalid ?? this.invalid,
        textLines: textLines ?? this.textLines,
        dropped: dropped ?? this.dropped,
        sampleRateHz: sampleRateHz ?? this.sampleRateHz,
        lastReadingAt: lastReadingAt ?? this.lastReadingAt,
        lastInvalidReason: lastInvalidReason ?? this.lastInvalidReason,
        latest: latest ?? this.latest,
      );
}

/// Creates transports; overridable in tests.
typedef TransportFactory = SensorTransport Function(TransportKind kind);

final transportFactoryProvider = Provider<TransportFactory>((ref) {
  return (kind) => switch (kind) {
        TransportKind.simulator => SimulatedGloveTransport(),
        TransportKind.usbSerial => createSerialTransport(),
      };
});

/// Whether USB serial works on this platform/browser.
final serialSupportedProvider =
    Provider<bool>((ref) => serialTransportSupported);

/// Owns the active transport, parses its lines and keeps statistics and
/// sample buffers.
class GloveConnectionController extends Notifier<GloveConnectionState> {
  /// Samples kept for live charts (~20 s at 50 Hz).
  static const liveCapacity = 1000;

  /// Samples kept for CSV export (~20 min at 50 Hz).
  static const recordCapacity = 60000;

  static const _maxReconnectAttempts = 3;
  static const publishInterval = Duration(milliseconds: 200);

  SensorTransport? _transport;
  StreamSubscription<String>? _sub;
  Timer? _publishTimer;
  int _baudRate = 115200;
  bool _userDisconnect = false;

  final _live = ListQueue<SensorReading>();
  final _recorded = ListQueue<SensorReading>();
  final _readings = StreamController<SensorReading>.broadcast();

  // Counters updated per line, published by timer.
  int _received = 0, _invalid = 0, _text = 0, _dropped = 0;
  int? _lastSeq;
  SensorReading? _latest;
  String? _lastInvalidReason;

  /// Every valid reading as it arrives.
  Stream<SensorReading> get readings => _readings.stream;

  /// Recent readings for live charts, oldest first.
  List<SensorReading> get liveBuffer => List.unmodifiable(_live);

  /// Readings recorded since the last reset, oldest first.
  List<SensorReading> get recorded => List.unmodifiable(_recorded);

  @override
  GloveConnectionState build() {
    ref.onDispose(() {
      _publishTimer?.cancel();
      _sub?.cancel();
      _transport?.close();
      _readings.close();
    });
    return const GloveConnectionState();
  }

  DateTime _now() => ref.read(clockProvider)();

  Future<void> connect(TransportKind kind, {int baudRate = 115200}) async {
    await disconnect(silent: true);
    _userDisconnect = false;
    _baudRate = baudRate;
    _resetCounters();
    state = GloveConnectionState(
      status: ConnectionStatus.connecting,
      kind: kind,
      origin: kind == TransportKind.simulator
          ? DataOrigin.simulated
          : DataOrigin.hardware,
    );

    final SensorTransport transport;
    try {
      transport = ref.read(transportFactoryProvider)(kind);
      await transport.open(baudRate: baudRate);
    } on TransportException catch (e) {
      state = GloveConnectionState(
        status: e.cancelled
            ? ConnectionStatus.disconnected
            : ConnectionStatus.error,
        kind: kind,
        message: e.userMessage,
      );
      return;
    } catch (e) {
      state = GloveConnectionState(
        status: ConnectionStatus.error,
        kind: kind,
        message: '$e',
      );
      return;
    }

    _transport = transport;
    _attach(transport);
    state = state.copyWith(
      status: ConnectionStatus.connected,
      origin: transport.origin,
      portLabel: transport.portLabel,
      clearMessage: true,
    );
    _publishTimer?.cancel();
    _publishTimer = Timer.periodic(publishInterval, (_) => _publish());
    // Ask the firmware to identify itself (it also does so on boot).
    unawaited(_send('HELLO'));
  }

  void _attach(SensorTransport transport) {
    _sub?.cancel();
    _sub = decodeLines(transport.bytes).listen(
      _onLine,
      onError: (Object e) => _onLost(e is TransportException ? e.userMessage : '$e'),
      onDone: () {
        if (!_userDisconnect && state.isConnected) {
          _onLost('The device closed the connection.');
        }
      },
      cancelOnError: true,
    );
  }

  /// Feeds one received line through the protocol parser. Public so tests
  /// and alternative transports can inject lines directly.
  @visibleForTesting
  void handleLine(String line) => _onLine(line);

  void _onLine(String line) {
    final origin = state.origin ?? DataOrigin.hardware;
    final message =
        GloveProtocol.parseLine(line, receivedAt: _now(), origin: origin);
    switch (message) {
      case ReadingMessage(:final reading):
        _received++;
        final seq = reading.sequence;
        if (seq != null && _lastSeq != null && seq > _lastSeq! + 1) {
          _dropped += seq - _lastSeq! - 1;
        }
        // A sequence that goes backwards means the board reset.
        if (seq != null) _lastSeq = seq;
        _latest = reading;
        _push(_live, reading, liveCapacity);
        _push(_recorded, reading, recordCapacity);
        _readings.add(reading);
      case HelloMessage(:final info):
        state = state.copyWith(device: info);
      case DeviceErrorMessage(:final message):
        state = state.copyWith(deviceError: message);
      case TextMessage(:final text):
        if (text.isNotEmpty) _text++;
      case InvalidMessage(:final reason):
        _invalid++;
        _lastInvalidReason = reason;
    }
  }

  static void _push(
      ListQueue<SensorReading> q, SensorReading r, int capacity) {
    q.addLast(r);
    while (q.length > capacity) {
      q.removeFirst();
    }
  }

  /// Publishes counters to [state]. Called by a timer; tests call it
  /// directly instead of waiting.
  @visibleForTesting
  void publishNow() => _publish();

  void _publish() {
    state = state.copyWith(
      received: _received,
      invalid: _invalid,
      textLines: _text,
      dropped: _dropped,
      sampleRateHz: _measureRate(),
      lastReadingAt: _latest?.receivedAt,
      lastInvalidReason: _lastInvalidReason,
      latest: _latest,
    );
  }

  /// Rate from device timestamps of the last ~100 samples.
  double? _measureRate() {
    if (_live.length < 5) return null;
    final recent = _live.toList().sublist(math.max(0, _live.length - 100));
    final span =
        recent.last.deviceTimestampMs - recent.first.deviceTimestampMs;
    if (span <= 0) return null;
    return (recent.length - 1) * 1000 / span;
  }

  Future<void> _onLost(String reason) async {
    _sub = null;
    final transport = _transport;
    if (_userDisconnect || transport == null) return;

    if (!transport.canReconnect) {
      _publishTimer?.cancel();
      state = state.copyWith(status: ConnectionStatus.error, message: reason);
      return;
    }

    for (var attempt = 1; attempt <= _maxReconnectAttempts; attempt++) {
      state = state.copyWith(
        status: ConnectionStatus.reconnecting,
        message: '$reason Reconnecting (attempt $attempt of '
            '$_maxReconnectAttempts)…',
      );
      await Future<void>.delayed(Duration(seconds: 1 << (attempt - 1)));
      if (_userDisconnect) return;
      try {
        await transport.reconnect(baudRate: _baudRate);
        _lastSeq = null;
        _attach(transport);
        state = state.copyWith(
            status: ConnectionStatus.connected,
            message: 'Reconnected after: $reason');
        unawaited(_send('HELLO'));
        return;
      } catch (_) {
        // Try again.
      }
    }
    _publishTimer?.cancel();
    state = state.copyWith(
      status: ConnectionStatus.error,
      message: '$reason Could not reconnect. Check the cable and press '
          'Connect.',
    );
  }

  Future<void> disconnect({bool silent = false}) async {
    _userDisconnect = true;
    _publishTimer?.cancel();
    final sub = _sub;
    final transport = _transport;
    _sub = null;
    _transport = null;
    // Update the UI first: closing a port can take a moment (or hang if the
    // device is mid-reset), and the user should not wait for it.
    if (!silent) {
      _publish();
      state = state.copyWith(status: ConnectionStatus.disconnected);
    }
    try {
      await sub?.cancel().timeout(const Duration(seconds: 2));
      await transport?.close().timeout(const Duration(seconds: 2));
    } on TimeoutException {
      // The port is released by the browser/OS when the page closes.
    }
  }

  /// Start / stop streaming on the device (firmware START / STOP).
  Future<void> setStreaming(bool on) => _send(on ? 'START' : 'STOP');

  Future<void> setSampleRate(int hz) => _send('RATE $hz');

  Future<void> _send(String command) async {
    try {
      await _transport?.writeLine(command);
    } catch (e) {
      state = state.copyWith(message: 'Could not send "$command": $e');
    }
  }

  /// Clears chart buffers, the recording and the counters.
  void resetData() {
    _live.clear();
    _recorded.clear();
    _resetCounters();
    _publish();
  }

  void _resetCounters() {
    _received = 0;
    _invalid = 0;
    _text = 0;
    _dropped = 0;
    _lastSeq = null;
    _latest = null;
    _lastInvalidReason = null;
  }
}

final gloveConnectionProvider =
    NotifierProvider<GloveConnectionController, GloveConnectionState>(
  GloveConnectionController.new,
);
