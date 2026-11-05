/// Where a record or measurement came from.
///
/// Every record carries its origin so simulated data can never be mixed up
/// with real measurements in charts, reports or exports.
enum DataOrigin {
  simulated('Simulated'),
  hardware('Hardware');

  const DataOrigin(this.label);
  final String label;

  bool get isSimulated => this == DataOrigin.simulated;
}

/// The cognitive / motor task types supported by the task engine.
enum TaskKind {
  reactionTime('Reaction Time'),
  fingerMovement('Finger Movement'),
  coordination('Coordination'),
  holdPosition('Hold Position');

  const TaskKind(this.label);
  final String label;
}
