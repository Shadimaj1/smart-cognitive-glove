import 'sensor_transport.dart';

/// Whether USB serial is available on this platform / browser.
bool get serialTransportSupported => false;

/// Why serial is unavailable, shown in the UI.
String get serialUnsupportedReason =>
    'USB serial is currently available in the web app on Chrome or Edge '
    '(Web Serial). Desktop serial support is planned.';

SensorTransport createSerialTransport() =>
    throw UnsupportedError(serialUnsupportedReason);
