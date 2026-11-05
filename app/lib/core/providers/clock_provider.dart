import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Current time source. Override in tests for deterministic results.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
