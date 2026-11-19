import 'package:flutter/foundation.dart';

import '../domain/research_enums.dart';

/// Three-axis value (accelerometer in m/s², gyroscope in deg/s).
@immutable
class Vector3 {
  const Vector3(this.x, this.y, this.z);

  final double x;
  final double y;
  final double z;

  @override
  bool operator ==(Object other) =>
      other is Vector3 && other.x == x && other.y == y && other.z == z;

  @override
  int get hashCode => Object.hash(x, y, z);

  @override
  String toString() => '($x, $y, $z)';
}

/// One sample from the glove (real or simulated).
///
/// Raw measurements only. Calibrated / normalised values are derived later
/// (Phase 5) and never overwrite these.
@immutable
class SensorReading {
  const SensorReading({
    required this.deviceTimestampMs,
    required this.receivedAt,
    required this.origin,
    this.sequence,
    this.accel,
    this.gyro,
    this.flex = const {},
    this.sessionId,
  });

  /// `millis()` on the ESP32 when the sample was taken.
  final int deviceTimestampMs;

  /// Host time when the line was received (used for charts and export).
  final DateTime receivedAt;

  /// Simulated or hardware. Every reading carries it.
  final DataOrigin origin;

  /// Firmware sequence number, used to detect dropped samples.
  final int? sequence;

  /// m/s². Null when the MPU6050 is not present.
  final Vector3? accel;

  /// deg/s. Null when the MPU6050 is not present.
  final Vector3? gyro;

  /// Raw ADC value (0-4095) per finger channel, e.g. {'finger1': 450}.
  final Map<String, int> flex;

  /// Experiment session this reading belongs to, when recording.
  final String? sessionId;

  SensorReading copyWith({String? sessionId}) => SensorReading(
        deviceTimestampMs: deviceTimestampMs,
        receivedAt: receivedAt,
        origin: origin,
        sequence: sequence,
        accel: accel,
        gyro: gyro,
        flex: flex,
        sessionId: sessionId ?? this.sessionId,
      );
}

/// Board information from the firmware's `hello` message.
@immutable
class DeviceInfo {
  const DeviceInfo({
    required this.firmware,
    required this.device,
    required this.mpu6050,
    required this.flexChannels,
    required this.sampleRateHz,
    required this.streaming,
  });

  final String firmware;
  final String device;
  final bool mpu6050;
  final int flexChannels;
  final int sampleRateHz;
  final bool streaming;
}
