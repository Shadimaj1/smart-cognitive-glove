import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import '../domain/research_enums.dart';
import 'sensor_transport.dart';

/// A software glove that behaves like the ESP32 firmware.
///
/// It emits the same JSON lines (hello + readings) and answers the same
/// commands (HELLO / START / STOP / RATE n), so simulated data goes through
/// exactly the same parsing and validation as real data. Everything it
/// produces is labelled [DataOrigin.simulated].
class SimulatedGloveTransport extends SensorTransport {
  SimulatedGloveTransport({
    this.flexChannels = 3,
    this.withMpu = true,
    int sampleRateHz = 50,
    int seed = 7,
  })  : _rateHz = sampleRateHz,
        _rng = math.Random(seed);

  final int flexChannels;
  final bool withMpu;
  final math.Random _rng;

  int _rateHz;
  bool _streaming = true;
  int _seq = 0;
  int _millis = 0;
  Timer? _timer;
  StreamController<List<int>>? _out;

  @override
  TransportKind get kind => TransportKind.simulator;

  @override
  DataOrigin get origin => DataOrigin.simulated;

  @override
  String get portLabel => 'Simulator';

  @override
  Stream<List<int>> get bytes {
    final out = _out;
    if (out == null) throw StateError('Transport not open');
    return out.stream;
  }

  @override
  Future<void> open({int baudRate = 115200}) async {
    await close();
    _out = StreamController<List<int>>();
    _millis = 0;
    _seq = 0;
    _emit(_helloJson());
    _restartTimer();
  }

  void _restartTimer() {
    _timer?.cancel();
    final periodMs = (1000 / _rateHz).round();
    _timer = Timer.periodic(Duration(milliseconds: periodMs), (_) {
      _millis += periodMs;
      if (_streaming) _emit(_readingJson());
    });
  }

  @override
  Future<void> writeLine(String line) async {
    final cmd = line.trim().toUpperCase();
    if (cmd == 'HELLO') {
      _emit(_helloJson());
    } else if (cmd == 'START' || cmd == 'STOP') {
      _streaming = cmd == 'START';
      _emit(_helloJson());
    } else if (cmd.startsWith('RATE ')) {
      final hz = int.tryParse(cmd.substring(5).trim());
      if (hz != null && hz >= 1 && hz <= 200) {
        _rateHz = hz;
        _restartTimer();
        _emit(_helloJson());
      } else {
        _emit(jsonEncode({'type': 'error', 'message': 'RATE must be 1-200'}));
      }
    } else if (cmd.isNotEmpty) {
      _emit(jsonEncode({'type': 'error', 'message': 'Unknown command'}));
    }
  }

  @override
  Future<void> close() async {
    _timer?.cancel();
    _timer = null;
    final out = _out;
    _out = null;
    // Not awaited: the done-future of a stream whose listener has already
    // cancelled never completes.
    unawaited(out?.close());
  }

  void _emit(String line) => _out?.add(utf8.encode('$line\n'));

  String _helloJson() => jsonEncode({
        'type': 'hello',
        'firmware': 'simulator-0.2.0',
        'device': 'Simulated glove',
        'mpu6050': withMpu,
        'flexChannels': flexChannels,
        'sampleRateHz': _rateHz,
        'streaming': _streaming,
      });

  double _noise(double amplitude) => (_rng.nextDouble() * 2 - 1) * amplitude;

  /// Hand slowly rotating and fingers bending in a repeating pattern,
  /// plus small physiological tremor (~8-10 Hz) and sensor noise.
  String _readingJson() {
    final t = _millis / 1000.0;
    final tilt = 0.35 * math.sin(2 * math.pi * 0.15 * t);
    final roll = 0.25 * math.sin(2 * math.pi * 0.11 * t + 1);
    final tremor = 0.08 * math.sin(2 * math.pi * 9 * t);
    const g = 9.80665;

    String f(double v) => v.toStringAsFixed(3);
    final m = <String, Object>{'timestamp': _millis, 'seq': _seq++};

    if (withMpu) {
      m['accel'] = {
        'x': double.parse(f(g * math.sin(roll) + tremor + _noise(0.05))),
        'y': double.parse(f(g * math.sin(tilt) + _noise(0.05))),
        'z': double.parse(
            f(g * math.cos(tilt) * math.cos(roll) + _noise(0.05))),
      };
      m['gyro'] = {
        'x': double.parse(f(
            0.35 * 2 * math.pi * 0.15 * math.cos(2 * math.pi * 0.15 * t) *
                    180 /
                    math.pi +
                _noise(0.8))),
        'y': double.parse(f(
            0.25 * 2 * math.pi * 0.11 * math.cos(2 * math.pi * 0.11 * t + 1) *
                    180 /
                    math.pi +
                _noise(0.8))),
        'z': double.parse(f(_noise(0.6) + 4 * tremor)),
      };
    }

    if (flexChannels > 0) {
      m['flex'] = {
        for (var i = 0; i < flexChannels; i++)
          'finger${i + 1}': _flexValue(t, i),
      };
    }
    return jsonEncode(m);
  }

  /// Relaxed ~1350, fully bent ~2900 (12-bit ADC), each finger out of phase.
  int _flexValue(double t, int finger) {
    final cycle = (math.sin(2 * math.pi * 0.25 * t - finger * 0.9) + 1) / 2;
    final bend = math.pow(cycle, 2).toDouble();
    final raw = 1350 + bend * 1550 + _noise(12);
    return raw.round().clamp(0, 4095);
  }
}
