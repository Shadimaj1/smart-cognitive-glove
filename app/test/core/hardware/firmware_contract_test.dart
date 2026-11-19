import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cognitive_glove/core/domain/research_enums.dart';
import 'package:smart_cognitive_glove/core/hardware/glove_protocol.dart';

/// Contract between the ESP32 firmware and the app's parser.
///
/// The fixtures are the exact bytes printed by the real sketch compiled for
/// the host (see firmware/host_test). Fake inputs used there:
///   GPIO32 = 1180, GPIO33 = 1225, GPIO34 = 2650 (GPIO35 = 4095 must never
///   appear), MPU6050 raw accel (320, -1250, 16100), gyro (131, -262, 13).
List<GloveMessage> parseFixture(String name) {
  final lines = File('test/fixtures/$name').readAsLinesSync();
  if (lines.isEmpty) throw StateError('Fixture $name is empty');
  return [
    for (final l in lines)
      GloveProtocol.parseLine(l,
          receivedAt: DateTime(2026, 11, 8), origin: DataOrigin.hardware),
  ];
}

void main() {
  group('firmware output with MPU6050', () {
    late List<GloveMessage> messages;
    setUpAll(() => messages = parseFixture('firmware_output_mpu.txt'));

    test('every line is understood (no invalid or unknown lines)', () {
      for (final m in messages) {
        expect(m, isNot(isA<InvalidMessage>()),
            reason: m is InvalidMessage ? '${m.line}: ${m.reason}' : '');
        expect(m, isNot(isA<TextMessage>()));
      }
    });

    test('hello matches the wiring and configuration', () {
      final hello = messages.whereType<HelloMessage>().first.info;
      expect(hello.firmware, 'scg-0.2.2');
      expect(hello.device, 'ESP32');
      expect(hello.mpu6050, isTrue);
      expect(hello.flexChannels, 3);
      expect(hello.sampleRateHz, 50);
      expect(hello.streaming, isTrue);
    });

    test('flex pins map to finger1..3 in wiring order', () {
      final r = messages.whereType<ReadingMessage>().first.reading;
      expect(r.flex.keys.toList(), ['finger1', 'finger2', 'finger3']);
      expect(r.flex['finger1'], 1180); // GPIO32 = Flex sensor 1
      expect(r.flex['finger2'], 1225); // GPIO33 = Flex sensor 2
      expect(r.flex['finger3'], 2650); // GPIO34 = Flex sensor 3
      expect(r.flex.values, isNot(contains(4095))); // GPIO35 unused
    });

    test('units: accel in m/s², gyro in deg/s, timestamp in ms', () {
      final readings =
          messages.whereType<ReadingMessage>().map((m) => m.reading).toList();
      final r = readings.first;
      expect(r.accel!.x, closeTo(320 / 16384 * 9.80665, 0.001));
      expect(r.accel!.z, closeTo(16100 / 16384 * 9.80665, 0.001));
      expect(r.gyro!.x, closeTo(1.0, 0.001));
      expect(r.gyro!.y, closeTo(-2.0, 0.001));

      // 50 Hz -> consecutive device timestamps 20 ms apart, seq +1.
      for (var i = 1; i < readings.length; i++) {
        expect(readings[i].deviceTimestampMs - readings[i - 1].deviceTimestampMs,
            20);
        expect(readings[i].sequence, readings[i - 1].sequence! + 1);
      }
    });

    test('commands are acknowledged in protocol form', () {
      final hellos = messages.whereType<HelloMessage>().toList();
      expect(hellos.last.info.sampleRateHz, 100); // after "RATE 100"
      expect(messages.whereType<DeviceErrorMessage>().single.message,
          'Unknown command');
    });
  });

  group('firmware output without MPU6050', () {
    late List<GloveMessage> messages;
    setUpAll(() => messages = parseFixture('firmware_output_no_mpu.txt'));

    test('reports the missing sensor and still streams flex values', () {
      expect(messages.first, isA<DeviceErrorMessage>());
      expect((messages.first as DeviceErrorMessage).message,
          contains('MPU6050 not detected'));
      final hello = messages.whereType<HelloMessage>().first.info;
      expect(hello.mpu6050, isFalse);

      final readings =
          messages.whereType<ReadingMessage>().map((m) => m.reading).toList();
      expect(readings, isNotEmpty);
      for (final r in readings) {
        expect(r.accel, isNull);
        expect(r.gyro, isNull);
        expect(r.flex.keys.toList(), ['finger1', 'finger2', 'finger3']);
      }
      expect(messages.whereType<InvalidMessage>(), isEmpty);
    });
  });

  group('firmware output with flex disabled (MPU6050 only)', () {
    late List<GloveMessage> messages;
    setUpAll(
        () => messages = parseFixture('firmware_output_mpu_flex_off.txt'));

    test('streams accel + gyro only and reports 0 flex channels', () {
      expect(messages.whereType<InvalidMessage>(), isEmpty);
      final hello = messages.whereType<HelloMessage>().first.info;
      expect(hello.flexChannels, 0);
      expect(hello.mpu6050, isTrue);
      final readings =
          messages.whereType<ReadingMessage>().map((m) => m.reading).toList();
      expect(readings, isNotEmpty);
      for (final r in readings) {
        expect(r.accel, isNotNull);
        expect(r.gyro, isNotNull);
        expect(r.flex, isEmpty);
      }
    });
  });

  group('firmware output with no sensors at all', () {
    test('sends status messages only, never empty readings', () {
      final messages = parseFixture('firmware_output_no_sensors.txt');
      expect(messages.whereType<InvalidMessage>(), isEmpty);
      expect(messages.whereType<ReadingMessage>(), isEmpty);
      expect(messages.whereType<HelloMessage>().first.info.mpu6050, isFalse);
    });
  });
}
