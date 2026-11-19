import 'dart:convert';

import '../domain/research_enums.dart';
import 'sensor_reading.dart';

/// A decoded line from the glove.
sealed class GloveMessage {
  const GloveMessage();
}

class ReadingMessage extends GloveMessage {
  const ReadingMessage(this.reading);
  final SensorReading reading;
}

class HelloMessage extends GloveMessage {
  const HelloMessage(this.info);
  final DeviceInfo info;
}

/// Error reported by the firmware itself (e.g. MPU6050 not detected).
class DeviceErrorMessage extends GloveMessage {
  const DeviceErrorMessage(this.message);
  final String message;
}

/// A non-JSON text line (boot log, debug print). Not an error.
class TextMessage extends GloveMessage {
  const TextMessage(this.text);
  final String text;
}

/// A line that looked like data but failed parsing or validation.
class InvalidMessage extends GloveMessage {
  const InvalidMessage(this.line, this.reason);
  final String line;
  final String reason;
}

/// Parser and validator for the glove's JSON-lines protocol.
///
/// One JSON object per line:
/// ```json
/// {"timestamp":123456,"seq":42,"accel":{"x":0.12,"y":0.34,"z":9.81},
///  "gyro":{"x":0.01,"y":0.02,"z":0.03},
///  "flex":{"finger1":450,"finger2":520,"finger3":610}}
/// ```
/// Lines with `"type":"hello"` / `"type":"error"` are status messages. A
/// reading needs a timestamp plus at least one of accel / gyro / flex.
abstract final class GloveProtocol {
  /// Accepted physical ranges. Values outside are rejected as corrupt.
  static const maxAccel = 160.0; // m/s² (MPU6050 max ±16 g)
  static const maxGyro = 2000.0; // deg/s (MPU6050 max range)
  static const maxFlexRaw = 4095; // 12-bit ADC
  static const maxLineLength = 1024;

  static GloveMessage parseLine(
    String rawLine, {
    required DateTime receivedAt,
    required DataOrigin origin,
  }) {
    final line = rawLine.trim();
    if (line.isEmpty) return const TextMessage('');
    if (line.length > maxLineLength) {
      return InvalidMessage(_clip(line), 'Line too long (${line.length} chars)');
    }
    // Anything that starts like JSON must parse as JSON; other lines are
    // boot/debug text and are ignored.
    if (!line.startsWith('{') && !line.startsWith('[')) {
      return TextMessage(line);
    }

    final Object? decoded;
    try {
      decoded = jsonDecode(line);
    } on FormatException catch (e) {
      return InvalidMessage(_clip(line), 'Malformed JSON: ${e.message}');
    }
    if (decoded is! Map<String, dynamic>) {
      return InvalidMessage(_clip(line), 'Expected a JSON object');
    }

    try {
      switch (decoded['type']) {
        case 'hello':
          return HelloMessage(_hello(decoded));
        case 'error':
          return DeviceErrorMessage('${decoded['message'] ?? 'Unknown error'}');
        case null:
        case 'reading':
          return ReadingMessage(_reading(decoded, receivedAt, origin));
        default:
          return InvalidMessage(
              _clip(line), 'Unknown message type "${decoded['type']}"');
      }
    } on FormatException catch (e) {
      return InvalidMessage(_clip(line), e.message);
    }
  }

  static DeviceInfo _hello(Map<String, dynamic> m) => DeviceInfo(
        firmware: '${m['firmware'] ?? 'unknown'}',
        device: '${m['device'] ?? 'unknown'}',
        mpu6050: m['mpu6050'] == true,
        flexChannels: _int(m['flexChannels']) ?? 0,
        sampleRateHz: _int(m['sampleRateHz']) ?? 0,
        streaming: m['streaming'] != false,
      );

  static SensorReading _reading(
      Map<String, dynamic> m, DateTime receivedAt, DataOrigin origin) {
    final ts = _int(m['timestamp']);
    if (ts == null || ts < 0) {
      throw const FormatException('Missing or invalid "timestamp"');
    }
    final accel = _vector(m['accel'], 'accel', maxAccel);
    final gyro = _vector(m['gyro'], 'gyro', maxGyro);
    final flex = _flex(m['flex']);
    if (accel == null && gyro == null && flex.isEmpty) {
      throw const FormatException('Reading has no sensor values');
    }
    final seq = _int(m['seq']);
    return SensorReading(
      deviceTimestampMs: ts,
      receivedAt: receivedAt,
      origin: origin,
      sequence: seq,
      accel: accel,
      gyro: gyro,
      flex: flex,
    );
  }

  static Vector3? _vector(Object? v, String name, double limit) {
    if (v == null) return null;
    if (v is! Map) throw FormatException('"$name" must be an object');
    double axis(String a) {
      final value = v[a];
      if (value is! num || !value.isFinite) {
        throw FormatException('"$name.$a" is missing or not a number');
      }
      if (value.abs() > limit) {
        throw FormatException('"$name.$a" out of range ($value)');
      }
      return value.toDouble();
    }

    return Vector3(axis('x'), axis('y'), axis('z'));
  }

  static Map<String, int> _flex(Object? v) {
    if (v == null) return const {};
    if (v is! Map) throw const FormatException('"flex" must be an object');
    final result = <String, int>{};
    for (final entry in v.entries) {
      final value = entry.value;
      if (value is! num || !value.isFinite || value != value.roundToDouble()) {
        throw FormatException('"flex.${entry.key}" must be an integer');
      }
      if (value < 0 || value > maxFlexRaw) {
        throw FormatException('"flex.${entry.key}" out of range ($value)');
      }
      result['${entry.key}'] = value.toInt();
    }
    // Keep a stable channel order: finger1, finger2, ... finger10.
    final keys = result.keys.toList()..sort(_naturalCompare);
    return {for (final k in keys) k: result[k]!};
  }

  static int? _int(Object? v) {
    if (v is int) return v;
    if (v is double && v.isFinite && v == v.roundToDouble()) return v.toInt();
    return null;
  }

  static int _naturalCompare(String a, String b) {
    final na = int.tryParse(a.replaceAll(RegExp(r'\D'), ''));
    final nb = int.tryParse(b.replaceAll(RegExp(r'\D'), ''));
    final prefix =
        a.replaceAll(RegExp(r'\d'), '').compareTo(b.replaceAll(RegExp(r'\d'), ''));
    if (prefix != 0 || na == null || nb == null) return a.compareTo(b);
    return na.compareTo(nb);
  }

  static String _clip(String s) => s.length <= 120 ? s : '${s.substring(0, 117)}...';
}
