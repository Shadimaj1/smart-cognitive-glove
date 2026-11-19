import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_cognitive_glove/core/domain/research_enums.dart';
import 'package:smart_cognitive_glove/core/hardware/glove_connection.dart';
import 'package:smart_cognitive_glove/core/hardware/glove_protocol.dart';
import 'package:smart_cognitive_glove/core/hardware/sensor_csv.dart';
import 'package:smart_cognitive_glove/core/hardware/sensor_reading.dart';
import 'package:smart_cognitive_glove/core/hardware/sensor_transport.dart';
import 'package:smart_cognitive_glove/core/hardware/serial_transport.dart';
import 'package:smart_cognitive_glove/core/hardware/simulated_glove_transport.dart';

final t0 = DateTime(2026, 11, 8, 15);

GloveMessage parse(String line, {DataOrigin origin = DataOrigin.hardware}) =>
    GloveProtocol.parseLine(line, receivedAt: t0, origin: origin);

/// In-memory transport driven by the test.
class FakeTransport extends SensorTransport {
  FakeTransport({this.failWith});

  final TransportException? failWith;
  final out = StreamController<List<int>>();
  final written = <String>[];
  bool closed = false;

  @override
  TransportKind get kind => TransportKind.usbSerial;
  @override
  DataOrigin get origin => DataOrigin.hardware;
  @override
  String get portLabel => 'Fake COM5';
  @override
  Stream<List<int>> get bytes => out.stream;

  @override
  Future<void> open({int baudRate = 115200}) async {
    if (failWith != null) throw failWith!;
  }

  @override
  Future<void> writeLine(String line) async => written.add(line);

  @override
  Future<void> close() async {
    closed = true;
    if (!out.isClosed) await out.close();
  }

  void send(String line) => out.add(utf8.encode('$line\n'));
}

const specLine = '{"timestamp":123456789,"accel":{"x":0.12,"y":0.34,"z":9.81},'
    '"gyro":{"x":0.01,"y":0.02,"z":0.03},'
    '"flex":{"finger1":450,"finger2":520,"finger3":610}}';

void main() {
  group('GloveProtocol', () {
    test('parses the documented reading message', () {
      final m = parse(specLine);
      expect(m, isA<ReadingMessage>());
      final r = (m as ReadingMessage).reading;
      expect(r.deviceTimestampMs, 123456789);
      expect(r.accel, const Vector3(0.12, 0.34, 9.81));
      expect(r.gyro, const Vector3(0.01, 0.02, 0.03));
      expect(r.flex, {'finger1': 450, 'finger2': 520, 'finger3': 610});
      expect(r.origin, DataOrigin.hardware);
      expect(r.receivedAt, t0);
    });

    test('accepts a reading without MPU6050 data', () {
      final m = parse('{"timestamp":10,"seq":3,"flex":{"finger1":2000}}');
      final r = (m as ReadingMessage).reading;
      expect(r.accel, isNull);
      expect(r.gyro, isNull);
      expect(r.sequence, 3);
    });

    test('parses hello and device error messages', () {
      final hello = parse('{"type":"hello","firmware":"scg-0.2.0",'
          '"device":"ESP32","mpu6050":false,"flexChannels":3,'
          '"sampleRateHz":50,"streaming":true}') as HelloMessage;
      expect(hello.info.firmware, 'scg-0.2.0');
      expect(hello.info.mpu6050, isFalse);
      expect(hello.info.flexChannels, 3);
      expect(hello.info.sampleRateHz, 50);

      final err = parse('{"type":"error","message":"MPU6050 not detected"}');
      expect((err as DeviceErrorMessage).message, 'MPU6050 not detected');
    });

    test('treats plain text lines as log output, not errors', () {
      expect(parse('Smart Cognitive Glove - Test OK'), isA<TextMessage>());
      expect(parse('ets Jun  8 2016 00:22:57'), isA<TextMessage>());
      expect(parse('   '), isA<TextMessage>());
    });

    test('rejects malformed and invalid data', () {
      final cases = {
        '{"timestamp":1,"accel":{"x":1,"y":2': 'Malformed',
        '{"accel":{"x":1,"y":2,"z":3}}': 'timestamp',
        '{"timestamp":-5,"flex":{"finger1":1}}': 'timestamp',
        '{"timestamp":1}': 'no sensor values',
        '{"timestamp":1,"accel":{"x":1,"y":2}}': 'accel.z',
        '{"timestamp":1,"accel":{"x":"1","y":2,"z":3}}': 'accel.x',
        '{"timestamp":1,"accel":{"x":999,"y":2,"z":3}}': 'out of range',
        '{"timestamp":1,"gyro":{"x":1,"y":2,"z":99999}}': 'out of range',
        '{"timestamp":1,"flex":{"finger1":12.5}}': 'integer',
        '{"timestamp":1,"flex":{"finger1":5000}}': 'out of range',
        '{"timestamp":1,"flex":[1,2,3]}': 'flex',
        '{"type":"telemetry","timestamp":1}': 'Unknown message type',
        '[1,2,3]': 'JSON object',
      };
      cases.forEach((line, reason) {
        final m = parse(line);
        expect(m, isA<InvalidMessage>(), reason: line);
        expect((m as InvalidMessage).reason, contains(reason), reason: line);
      });
    });

    test('rejects absurdly long lines', () {
      final m = parse('{"timestamp":1,"x":"${'a' * 2000}"}');
      expect(m, isA<InvalidMessage>());
    });

    test('orders flex channels naturally (finger2 before finger10)', () {
      final r = (parse('{"timestamp":1,"flex":{"finger10":1,"finger2":2,'
              '"finger1":3}}') as ReadingMessage)
          .reading;
      expect(r.flex.keys.toList(), ['finger1', 'finger2', 'finger10']);
    });
  });

  group('decodeLines', () {
    test('handles chunk boundaries and CRLF', () async {
      final bytes = Stream<List<int>>.fromIterable([
        utf8.encode('{"timestamp":1,'),
        utf8.encode('"flex":{"finger1":5}}\r\nhel'),
        utf8.encode('lo\n'),
      ]);
      expect(await decodeLines(bytes).toList(),
          ['{"timestamp":1,"flex":{"finger1":5}}', 'hello']);
    });
  });

  group('SimulatedGloveTransport', () {
    test('speaks the firmware protocol and answers commands', () async {
      final sim = SimulatedGloveTransport(sampleRateHz: 100);
      await sim.open();
      final lines = <String>[];
      final sub = decodeLines(sim.bytes).listen(lines.add);
      await Future<void>.delayed(const Duration(milliseconds: 250));

      expect(parse(lines.first, origin: DataOrigin.simulated),
          isA<HelloMessage>());
      final readings = lines
          .skip(1)
          .map((l) => parse(l, origin: DataOrigin.simulated))
          .toList();
      expect(readings.length, greaterThan(5));
      for (final m in readings) {
        expect(m, isA<ReadingMessage>());
        final r = (m as ReadingMessage).reading;
        expect(r.origin, DataOrigin.simulated);
        expect(r.accel, isNotNull);
        expect(r.flex.length, 3);
        expect(r.flex.values.every((v) => v >= 0 && v <= 4095), isTrue);
      }

      await sim.writeLine('STOP');
      await Future<void>.delayed(const Duration(milliseconds: 30));
      final countAfterStop = lines.length;
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(lines.length, countAfterStop); // no more readings

      await sim.writeLine('RATE 25');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final hello = parse(lines.last) as HelloMessage;
      expect(hello.info.sampleRateHz, 25);

      await sub.cancel();
      await sim.close();
    });
  });

  group('GloveConnectionController', () {
    late FakeTransport fake;
    late ProviderContainer container;

    ProviderContainer make(SensorTransport transport) {
      final c = ProviderContainer(overrides: [
        transportFactoryProvider.overrideWithValue((_) => transport),
      ]);
      addTearDown(c.dispose);
      return c;
    }

    setUp(() {
      fake = FakeTransport();
      container = make(fake);
    });

    test('connects, sends HELLO and counts messages', () async {
      final ctrl = container.read(gloveConnectionProvider.notifier);
      await ctrl.connect(TransportKind.usbSerial);
      expect(container.read(gloveConnectionProvider).status,
          ConnectionStatus.connected);
      expect(fake.written, contains('HELLO'));

      fake
        ..send('{"type":"hello","firmware":"scg-0.2.0","device":"ESP32",'
            '"mpu6050":true,"flexChannels":3,"sampleRateHz":50}')
        ..send('boot log line')
        ..send('{"timestamp":0,"seq":0,"flex":{"finger1":1}}')
        ..send('{"timestamp":20,"seq":1,"flex":{"finger1":2}}')
        ..send('{"timestamp":80,"seq":4,"flex":{"finger1":3}}') // 2 dropped
        ..send('{"timestamp":100,"flex":{"finger1":99999}}') // invalid
        ..send('{"timestamp":100,"seq":5,"flex":{"finger1":4}}');
      await Future<void>.delayed(Duration.zero);
      ctrl.publishNow();

      final s = container.read(gloveConnectionProvider);
      expect(s.device?.firmware, 'scg-0.2.0');
      expect(s.received, 4);
      expect(s.invalid, 1);
      expect(s.textLines, 1);
      expect(s.dropped, 2);
      expect(s.qualityPct, closeTo(4 / 7 * 100, 1e-9));
      expect(s.latest?.flex['finger1'], 4);
      expect(s.isHardware, isTrue);
      expect(ctrl.recorded.length, 4);
      expect(ctrl.liveBuffer.every((r) => r.origin == DataOrigin.hardware),
          isTrue);
    });

    test('sends streaming and rate commands', () async {
      final ctrl = container.read(gloveConnectionProvider.notifier);
      await ctrl.connect(TransportKind.usbSerial);
      await ctrl.setStreaming(false);
      await ctrl.setSampleRate(100);
      expect(fake.written, containsAll(['STOP', 'RATE 100']));
    });

    test('reports a lost connection when the transport fails', () async {
      final ctrl = container.read(gloveConnectionProvider.notifier);
      await ctrl.connect(TransportKind.usbSerial);
      fake.out.addError(const TransportException('Cable unplugged'));
      await Future<void>.delayed(Duration.zero);
      final s = container.read(gloveConnectionProvider);
      expect(s.status, ConnectionStatus.error);
      expect(s.message, contains('Cable unplugged'));
    });

    test('a cancelled port chooser is not an error', () async {
      final c = make(FakeTransport(
          failWith: const TransportException('No port selected.',
              cancelled: true)));
      await c
          .read(gloveConnectionProvider.notifier)
          .connect(TransportKind.usbSerial);
      expect(c.read(gloveConnectionProvider).status,
          ConnectionStatus.disconnected);
    });

    test('a busy port surfaces the error message', () async {
      final c = make(FakeTransport(
          failWith: const TransportException('Could not open the port.')));
      await c
          .read(gloveConnectionProvider.notifier)
          .connect(TransportKind.usbSerial);
      final s = c.read(gloveConnectionProvider);
      expect(s.status, ConnectionStatus.error);
      expect(s.message, 'Could not open the port.');
    });

    test('disconnect closes the transport; reset clears data', () async {
      final ctrl = container.read(gloveConnectionProvider.notifier);
      await ctrl.connect(TransportKind.usbSerial);
      fake.send('{"timestamp":0,"seq":0,"flex":{"finger1":1}}');
      await Future<void>.delayed(Duration.zero);
      await ctrl.disconnect();
      expect(fake.closed, isTrue);
      expect(container.read(gloveConnectionProvider).status,
          ConnectionStatus.disconnected);
      expect(ctrl.recorded, isNotEmpty);
      ctrl.resetData();
      expect(ctrl.recorded, isEmpty);
      expect(container.read(gloveConnectionProvider).received, 0);
    });

    test('measures the sampling rate from device timestamps', () async {
      final ctrl = container.read(gloveConnectionProvider.notifier);
      await ctrl.connect(TransportKind.usbSerial);
      for (var i = 0; i < 50; i++) {
        fake.send('{"timestamp":${i * 20},"seq":$i,"flex":{"finger1":1}}');
      }
      await Future<void>.delayed(Duration.zero);
      ctrl.publishNow();
      expect(container.read(gloveConnectionProvider).sampleRateHz,
          closeTo(50, 0.01));
    });
  });

  group('SensorCsv', () {
    test('writes raw values with origin and flex columns', () {
      final csv = SensorCsv.encode([
        SensorReading(
          deviceTimestampMs: 20,
          receivedAt: DateTime.utc(2026, 11, 8, 13),
          origin: DataOrigin.hardware,
          sequence: 1,
          accel: const Vector3(0.1, 0.2, 9.8),
          gyro: const Vector3(1, 2, 3),
          flex: const {'finger1': 450, 'finger2': 520},
        ),
        SensorReading(
          deviceTimestampMs: 40,
          receivedAt: DateTime.utc(2026, 11, 8, 13, 0, 0, 20),
          origin: DataOrigin.hardware,
          flex: const {'finger1': 451},
        ),
      ]);
      final lines = const LineSplitter().convert(csv);
      expect(lines.first,
          'received_at,device_ms,seq,origin,session_id,accel_x_ms2,'
          'accel_y_ms2,accel_z_ms2,gyro_x_dps,gyro_y_dps,gyro_z_dps,'
          'finger1_raw,finger2_raw');
      expect(lines[1],
          '2026-11-08T13:00:00.000Z,20,1,hardware,,0.1000,0.2000,9.8000,'
          '1.0000,2.0000,3.0000,450,520');
      expect(lines[2], endsWith(',hardware,,,,,,,,451,'));
    });
  });

  test('serial transport is unavailable outside the browser', () {
    expect(serialTransportSupported, isFalse);
    expect(createSerialTransport, throwsUnsupportedError);
  });
}
