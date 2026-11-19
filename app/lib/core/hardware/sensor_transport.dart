import 'dart:async';
import 'dart:convert';

import '../domain/research_enums.dart';

/// How the app reaches the glove.
enum TransportKind {
  simulator('Simulator', 'Built-in simulated glove'),
  usbSerial('USB serial', 'ESP32 over USB (Web Serial in Chrome / Edge)');

  const TransportKind(this.label, this.description);
  final String label;
  final String description;
}

/// Thrown when a transport cannot be opened. [userMessage] is shown as-is.
class TransportException implements Exception {
  const TransportException(this.userMessage, {this.cancelled = false});

  final String userMessage;

  /// The user dismissed the port chooser; not an error worth surfacing.
  final bool cancelled;

  @override
  String toString() => userMessage;
}

/// A byte stream to and from the glove.
///
/// Implementations: [SimulatedGloveTransport] and the platform serial
/// transport (`createSerialTransport`). Platform differences stay inside the
/// implementation; the rest of the app only sees text lines.
abstract class SensorTransport {
  TransportKind get kind;

  /// Origin stamped on every reading from this transport.
  DataOrigin get origin;

  /// Human-readable port name, available after [open].
  String get portLabel;

  /// Opens the connection. Serial transports may show a port chooser.
  /// [baudRate] is ignored by transports that have no baud rate.
  Future<void> open({int baudRate = 115200});

  /// Raw bytes received. Completes when the connection closes; emits an
  /// error when it is lost (e.g. the cable was unplugged).
  Stream<List<int>> get bytes;

  /// Sends one text line (a newline is appended).
  Future<void> writeLine(String line);

  Future<void> close();

  /// Whether a previously opened port can be reopened without a chooser
  /// (used for automatic reconnection).
  bool get canReconnect => false;

  Future<void> reconnect({int baudRate = 115200}) => open(baudRate: baudRate);
}

/// Decodes a byte stream into text lines (UTF-8, `\n` or `\r\n`).
/// Malformed UTF-8 is replaced rather than throwing.
Stream<String> decodeLines(Stream<List<int>> bytes) => bytes
    .transform(const Utf8Decoder(allowMalformed: true))
    .transform(const LineSplitter());
