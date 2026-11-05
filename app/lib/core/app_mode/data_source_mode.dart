import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Where sensor data comes from.
///
/// The physical glove is not assembled yet, so the app runs in
/// [DataSourceMode.simulation]. [DataSourceMode.hardware] becomes selectable
/// once a real transport (USB serial / BLE) is implemented in Phase 7; until
/// then the UI must never claim a hardware connection.
enum DataSourceMode {
  simulation('Simulation', 'Simulated sensor data - not real measurements'),
  hardware('Hardware', 'Live measurements from the ESP32 glove');

  const DataSourceMode(this.label, this.description);

  final String label;
  final String description;

  bool get isSimulated => this == DataSourceMode.simulation;
}

/// Whether a hardware transport is implemented in this build.
///
/// Kept as a provider so Phase 7 can flip it per platform (e.g. desktop
/// serial available, web/mobile pending) and tests can override it.
final hardwareTransportAvailableProvider = Provider<bool>((ref) => false);

class DataSourceModeController extends Notifier<DataSourceMode> {
  @override
  DataSourceMode build() => DataSourceMode.simulation;

  /// Switches mode. Hardware mode is refused while no transport exists.
  bool select(DataSourceMode mode) {
    if (mode == DataSourceMode.hardware &&
        !ref.read(hardwareTransportAvailableProvider)) {
      return false;
    }
    state = mode;
    return true;
  }
}

final dataSourceModeProvider =
    NotifierProvider<DataSourceModeController, DataSourceMode>(
  DataSourceModeController.new,
);
