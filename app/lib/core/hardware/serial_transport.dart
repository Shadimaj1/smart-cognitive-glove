/// Platform serial transport.
///
/// * Web (Chrome / Edge on desktop): Web Serial API.
/// * Other platforms: not implemented yet (desktop serial via
///   flutter_libserialport and Android/iOS BLE are planned).
library;

export 'serial_transport_stub.dart'
    if (dart.library.js_interop) 'web_serial_transport.dart';
