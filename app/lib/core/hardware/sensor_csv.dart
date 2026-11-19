import 'sensor_reading.dart';

/// CSV export of raw sensor readings.
///
/// Raw values only (no calibration). The `origin` column marks every row as
/// simulated or hardware, so exported files can never be mistaken.
abstract final class SensorCsv {
  static String encode(List<SensorReading> readings) {
    final flexKeys = <String>{
      for (final r in readings) ...r.flex.keys,
    }.toList()
      ..sort((a, b) {
        final na = int.tryParse(a.replaceAll(RegExp(r'\D'), '')) ?? 0;
        final nb = int.tryParse(b.replaceAll(RegExp(r'\D'), '')) ?? 0;
        return na != nb ? na.compareTo(nb) : a.compareTo(b);
      });

    final header = [
      'received_at',
      'device_ms',
      'seq',
      'origin',
      'session_id',
      'accel_x_ms2',
      'accel_y_ms2',
      'accel_z_ms2',
      'gyro_x_dps',
      'gyro_y_dps',
      'gyro_z_dps',
      for (final k in flexKeys) '${k}_raw',
    ];

    final buffer = StringBuffer()..writeln(header.join(','));
    for (final r in readings) {
      final row = [
        r.receivedAt.toUtc().toIso8601String(),
        '${r.deviceTimestampMs}',
        r.sequence?.toString() ?? '',
        r.origin.name,
        _escape(r.sessionId ?? ''),
        _num(r.accel?.x),
        _num(r.accel?.y),
        _num(r.accel?.z),
        _num(r.gyro?.x),
        _num(r.gyro?.y),
        _num(r.gyro?.z),
        for (final k in flexKeys) r.flex[k]?.toString() ?? '',
      ];
      buffer.writeln(row.join(','));
    }
    return buffer.toString();
  }

  static String _num(double? v) => v == null ? '' : v.toStringAsFixed(4);

  static String _escape(String v) =>
      v.contains(RegExp(r'[",\n]')) ? '"${v.replaceAll('"', '""')}"' : v;
}
