import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import '../domain/research_enums.dart';
import 'sensor_transport.dart';

// ---------------------------------------------------------------------------
// Minimal Web Serial bindings (https://wicg.github.io/serial/).
// Only what the glove needs; kept private to this file.
// ---------------------------------------------------------------------------

extension type _Serial._(JSObject _) implements JSObject {
  external JSPromise<_SerialPort> requestPort();
}

extension type _SerialPort._(JSObject _) implements JSObject {
  external JSPromise<JSAny?> open(_OpenOptions options);
  external JSPromise<JSAny?> close();
  external JSPromise<JSAny?> setSignals(_Signals signals);
  external _ReadableStream? get readable;
  external _WritableStream? get writable;
  external _PortInfo getInfo();
}

extension type _OpenOptions._(JSObject _) implements JSObject {
  external factory _OpenOptions({int baudRate, int bufferSize});
}

extension type _Signals._(JSObject _) implements JSObject {
  external factory _Signals({bool dataTerminalReady, bool requestToSend});
}

extension type _PortInfo._(JSObject _) implements JSObject {
  external int? get usbVendorId;
  external int? get usbProductId;
}

extension type _ReadableStream._(JSObject _) implements JSObject {
  external _Reader getReader();
}

extension type _Reader._(JSObject _) implements JSObject {
  external JSPromise<_ReadResult> read();
  external JSPromise<JSAny?> cancel();
  external void releaseLock();
}

extension type _ReadResult._(JSObject _) implements JSObject {
  external bool get done;
  external JSUint8Array? get value;
}

extension type _WritableStream._(JSObject _) implements JSObject {
  external _Writer getWriter();
}

extension type _Writer._(JSObject _) implements JSObject {
  external JSPromise<JSAny?> write(JSUint8Array chunk);
  external void releaseLock();
}

_Serial? get _serial {
  final navigator = globalContext.getProperty<JSObject?>('navigator'.toJS);
  if (navigator == null || !navigator.has('serial')) return null;
  return navigator.getProperty<_Serial?>('serial'.toJS);
}

/// Web Serial is available (Chrome / Edge desktop, secure context).
bool get serialTransportSupported => _serial != null;

String get serialUnsupportedReason =>
    'This browser has no Web Serial support. Open the app in Chrome or Edge '
    'on a computer (served from localhost or https).';

SensorTransport createSerialTransport() => WebSerialTransport();

/// USB serial through the browser's Web Serial API.
///
/// The browser shows its own port chooser on the first [open]; after that the
/// same port can be reopened without a prompt ([reconnect]).
class WebSerialTransport extends SensorTransport {
  _SerialPort? _port;
  _Reader? _reader;
  StreamController<List<int>>? _out;
  bool _closing = false;
  String _label = 'USB serial';

  @override
  TransportKind get kind => TransportKind.usbSerial;

  @override
  DataOrigin get origin => DataOrigin.hardware;

  @override
  String get portLabel => _label;

  @override
  bool get canReconnect => _port != null;

  @override
  Stream<List<int>> get bytes {
    final out = _out;
    if (out == null) throw StateError('Transport not open');
    return out.stream;
  }

  @override
  Future<void> open({int baudRate = 115200}) async {
    final serial = _serial;
    if (serial == null) throw TransportException(serialUnsupportedReason);

    final _SerialPort port;
    try {
      port = await serial.requestPort().toDart;
    } catch (e) {
      final text = e.toString();
      if (text.contains('NotFoundError') || text.contains('No port selected')) {
        throw const TransportException('No port selected.', cancelled: true);
      }
      throw TransportException('Could not access serial ports: $text');
    }
    _port = port;
    await _openPort(baudRate);
  }

  @override
  Future<void> reconnect({int baudRate = 115200}) async {
    if (_port == null) return open(baudRate: baudRate);
    await _openPort(baudRate);
  }

  Future<void> _openPort(int baudRate) async {
    final port = _port!;
    _closing = false;
    try {
      await port.open(_OpenOptions(baudRate: baudRate, bufferSize: 8192)).toDart;
    } catch (e) {
      final text = e.toString();
      if (text.contains('already open')) {
        // Opened earlier in this tab; continue with the existing handle.
      } else {
        throw TransportException(
          'Could not open the port. Close the Arduino IDE Serial Monitor or '
          'any other program using it, then try again. ($text)',
        );
      }
    }

    // Classic ESP32 boards wire DTR/RTS to EN/BOOT. Release both lines so the
    // board runs normally (this may reset it once, which re-sends "hello").
    try {
      await port
          .setSignals(_Signals(dataTerminalReady: false, requestToSend: false))
          .toDart;
    } catch (_) {
      // Some adapters do not support control signals; harmless.
    }

    final info = port.getInfo();
    final vid = info.usbVendorId;
    final pid = info.usbProductId;
    _label = vid == null
        ? 'USB serial'
        : 'USB ${_vendorName(vid)} '
            '(${vid.toRadixString(16).padLeft(4, '0')}:'
            '${(pid ?? 0).toRadixString(16).padLeft(4, '0')})';

    _out = StreamController<List<int>>();
    unawaited(_pump(port));
  }

  Future<void> _pump(_SerialPort port) async {
    final readable = port.readable;
    if (readable == null) {
      _out?.addError(const TransportException('Port is not readable.'));
      unawaited(_out?.close());
      return;
    }
    final reader = readable.getReader();
    _reader = reader;
    try {
      while (true) {
        final result = await reader.read().toDart;
        if (result.done) break;
        final chunk = result.value;
        if (chunk != null) _out?.add(chunk.toDart);
      }
    } catch (e) {
      if (!_closing) {
        _out?.addError(TransportException(
            'Connection lost (device unplugged or reset). $e'));
      }
    } finally {
      try {
        reader.releaseLock();
      } catch (_) {}
      _reader = null;
      if (!_closing) {
        try {
          await port.close().toDart;
        } catch (_) {}
      }
      unawaited(_out?.close());
    }
  }

  @override
  Future<void> writeLine(String line) async {
    final writable = _port?.writable;
    if (writable == null) return;
    final writer = writable.getWriter();
    try {
      await writer
          .write(Uint8List.fromList(utf8.encode('$line\n')).toJS)
          .toDart;
    } finally {
      writer.releaseLock();
    }
  }

  @override
  Future<void> close() async {
    _closing = true;
    try {
      await _reader?.cancel().toDart;
    } catch (_) {}
    // Give the read loop a moment to release its lock.
    await Future<void>.delayed(const Duration(milliseconds: 50));
    try {
      await _port?.close().toDart;
    } catch (_) {}
    final out = _out;
    _out = null;
    // Not awaited: see SimulatedGloveTransport.close.
    if (out != null && !out.isClosed) unawaited(out.close());
  }

  static String _vendorName(int vid) => switch (vid) {
        0x10C4 => 'CP210x',
        0x1A86 => 'CH340',
        0x0403 => 'FTDI',
        0x303A => 'Espressif',
        _ => 'device',
      };
}
