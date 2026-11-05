// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'session_record.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SessionRecord {

 String get id; String get participantCode; String get experimentName; TaskKind get task; DateTime get startedAt; Duration get duration; DataOrigin get origin;/// Number of stimuli / movement prompts presented.
 int get trials; int get correct; int get missed; int get falseStarts;/// Reaction time of each correct response in milliseconds.
 List<double> get reactionTimesMs;/// Finger-movement accuracy (0-100), when the task measures movement.
 double? get movementAccuracyPct;/// Hold-position stability (0-100, higher is steadier).
 double? get stabilityPct;/// Mean time to reach the movement target in milliseconds.
 double? get movementDurationMs;
/// Create a copy of SessionRecord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionRecordCopyWith<SessionRecord> get copyWith => _$SessionRecordCopyWithImpl<SessionRecord>(this as SessionRecord, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SessionRecord;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionRecord&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.participantCode, _this.participantCode) || other.participantCode == _this.participantCode)&&(identical(other.experimentName, _this.experimentName) || other.experimentName == _this.experimentName)&&(identical(other.task, _this.task) || other.task == _this.task)&&(identical(other.startedAt, _this.startedAt) || other.startedAt == _this.startedAt)&&(identical(other.duration, _this.duration) || other.duration == _this.duration)&&(identical(other.origin, _this.origin) || other.origin == _this.origin)&&(identical(other.trials, _this.trials) || other.trials == _this.trials)&&(identical(other.correct, _this.correct) || other.correct == _this.correct)&&(identical(other.missed, _this.missed) || other.missed == _this.missed)&&(identical(other.falseStarts, _this.falseStarts) || other.falseStarts == _this.falseStarts)&&const DeepCollectionEquality().equals(other.reactionTimesMs, _this.reactionTimesMs)&&(identical(other.movementAccuracyPct, _this.movementAccuracyPct) || other.movementAccuracyPct == _this.movementAccuracyPct)&&(identical(other.stabilityPct, _this.stabilityPct) || other.stabilityPct == _this.stabilityPct)&&(identical(other.movementDurationMs, _this.movementDurationMs) || other.movementDurationMs == _this.movementDurationMs));
}


@override
int get hashCode {
  final _this = this as SessionRecord;
  return Object.hash(runtimeType,_this.id,_this.participantCode,_this.experimentName,_this.task,_this.startedAt,_this.duration,_this.origin,_this.trials,_this.correct,_this.missed,_this.falseStarts,const DeepCollectionEquality().hash(_this.reactionTimesMs),_this.movementAccuracyPct,_this.stabilityPct,_this.movementDurationMs);
}

@override
String toString() {
  final _this = this as SessionRecord;
  return 'SessionRecord(id: ${_this.id}, participantCode: ${_this.participantCode}, experimentName: ${_this.experimentName}, task: ${_this.task}, startedAt: ${_this.startedAt}, duration: ${_this.duration}, origin: ${_this.origin}, trials: ${_this.trials}, correct: ${_this.correct}, missed: ${_this.missed}, falseStarts: ${_this.falseStarts}, reactionTimesMs: ${_this.reactionTimesMs}, movementAccuracyPct: ${_this.movementAccuracyPct}, stabilityPct: ${_this.stabilityPct}, movementDurationMs: ${_this.movementDurationMs})';
}


}

/// @nodoc
abstract mixin class $SessionRecordCopyWith<$Res>  {
  factory $SessionRecordCopyWith(SessionRecord value, $Res Function(SessionRecord) _then) = _$SessionRecordCopyWithImpl;
@useResult
$Res call({
 String id, String participantCode, String experimentName, TaskKind task, DateTime startedAt, Duration duration, DataOrigin origin, int trials, int correct, int missed, int falseStarts, List<double> reactionTimesMs, double? movementAccuracyPct, double? stabilityPct, double? movementDurationMs
});




}
/// @nodoc
class _$SessionRecordCopyWithImpl<$Res>
    implements $SessionRecordCopyWith<$Res> {
  _$SessionRecordCopyWithImpl(this._self, this._then);

  final SessionRecord _self;
  final $Res Function(SessionRecord) _then;

/// Create a copy of SessionRecord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? participantCode = null,Object? experimentName = null,Object? task = null,Object? startedAt = null,Object? duration = null,Object? origin = null,Object? trials = null,Object? correct = null,Object? missed = null,Object? falseStarts = null,Object? reactionTimesMs = null,Object? movementAccuracyPct = freezed,Object? stabilityPct = freezed,Object? movementDurationMs = freezed,}) {
  return _then(SessionRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,participantCode: null == participantCode ? _self.participantCode : participantCode // ignore: cast_nullable_to_non_nullable
as String,experimentName: null == experimentName ? _self.experimentName : experimentName // ignore: cast_nullable_to_non_nullable
as String,task: null == task ? _self.task : task // ignore: cast_nullable_to_non_nullable
as TaskKind,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration,origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as DataOrigin,trials: null == trials ? _self.trials : trials // ignore: cast_nullable_to_non_nullable
as int,correct: null == correct ? _self.correct : correct // ignore: cast_nullable_to_non_nullable
as int,missed: null == missed ? _self.missed : missed // ignore: cast_nullable_to_non_nullable
as int,falseStarts: null == falseStarts ? _self.falseStarts : falseStarts // ignore: cast_nullable_to_non_nullable
as int,reactionTimesMs: null == reactionTimesMs ? _self.reactionTimesMs : reactionTimesMs // ignore: cast_nullable_to_non_nullable
as List<double>,movementAccuracyPct: freezed == movementAccuracyPct ? _self.movementAccuracyPct : movementAccuracyPct // ignore: cast_nullable_to_non_nullable
as double?,stabilityPct: freezed == stabilityPct ? _self.stabilityPct : stabilityPct // ignore: cast_nullable_to_non_nullable
as double?,movementDurationMs: freezed == movementDurationMs ? _self.movementDurationMs : movementDurationMs // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [SessionRecord].
extension SessionRecordPatterns on SessionRecord {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SessionRecord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SessionRecord() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SessionRecord value)  $default,){
final _that = this;
switch (_that) {
case _SessionRecord():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SessionRecord value)?  $default,){
final _that = this;
switch (_that) {
case _SessionRecord() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String participantCode,  String experimentName,  TaskKind task,  DateTime startedAt,  Duration duration,  DataOrigin origin,  int trials,  int correct,  int missed,  int falseStarts,  List<double> reactionTimesMs,  double? movementAccuracyPct,  double? stabilityPct,  double? movementDurationMs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SessionRecord() when $default != null:
return $default(_that.id,_that.participantCode,_that.experimentName,_that.task,_that.startedAt,_that.duration,_that.origin,_that.trials,_that.correct,_that.missed,_that.falseStarts,_that.reactionTimesMs,_that.movementAccuracyPct,_that.stabilityPct,_that.movementDurationMs);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String participantCode,  String experimentName,  TaskKind task,  DateTime startedAt,  Duration duration,  DataOrigin origin,  int trials,  int correct,  int missed,  int falseStarts,  List<double> reactionTimesMs,  double? movementAccuracyPct,  double? stabilityPct,  double? movementDurationMs)  $default,) {final _that = this;
switch (_that) {
case _SessionRecord():
return $default(_that.id,_that.participantCode,_that.experimentName,_that.task,_that.startedAt,_that.duration,_that.origin,_that.trials,_that.correct,_that.missed,_that.falseStarts,_that.reactionTimesMs,_that.movementAccuracyPct,_that.stabilityPct,_that.movementDurationMs);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String participantCode,  String experimentName,  TaskKind task,  DateTime startedAt,  Duration duration,  DataOrigin origin,  int trials,  int correct,  int missed,  int falseStarts,  List<double> reactionTimesMs,  double? movementAccuracyPct,  double? stabilityPct,  double? movementDurationMs)?  $default,) {final _that = this;
switch (_that) {
case _SessionRecord() when $default != null:
return $default(_that.id,_that.participantCode,_that.experimentName,_that.task,_that.startedAt,_that.duration,_that.origin,_that.trials,_that.correct,_that.missed,_that.falseStarts,_that.reactionTimesMs,_that.movementAccuracyPct,_that.stabilityPct,_that.movementDurationMs);case _:
  return null;

}
}

}

/// @nodoc


class _SessionRecord extends SessionRecord {
  const _SessionRecord({required this.id, required this.participantCode, required this.experimentName, required this.task, required this.startedAt, required this.duration, required this.origin, required this.trials, required this.correct, required this.missed, required this.falseStarts,  List<double> reactionTimesMs = const <double>[], this.movementAccuracyPct, this.stabilityPct, this.movementDurationMs}): _reactionTimesMs = reactionTimesMs,super._();
  

@override final  String id;
@override final  String participantCode;
@override final  String experimentName;
@override final  TaskKind task;
@override final  DateTime startedAt;
@override final  Duration duration;
@override final  DataOrigin origin;
/// Number of stimuli / movement prompts presented.
@override final  int trials;
@override final  int correct;
@override final  int missed;
@override final  int falseStarts;
/// Reaction time of each correct response in milliseconds.
 final  List<double> _reactionTimesMs;
/// Reaction time of each correct response in milliseconds.
@override@JsonKey() List<double> get reactionTimesMs {
  if (_reactionTimesMs is EqualUnmodifiableListView) return _reactionTimesMs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_reactionTimesMs);
}

/// Finger-movement accuracy (0-100), when the task measures movement.
@override final  double? movementAccuracyPct;
/// Hold-position stability (0-100, higher is steadier).
@override final  double? stabilityPct;
/// Mean time to reach the movement target in milliseconds.
@override final  double? movementDurationMs;

/// Create a copy of SessionRecord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SessionRecordCopyWith<_SessionRecord> get copyWith => __$SessionRecordCopyWithImpl<_SessionRecord>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SessionRecord&&(identical(other.id, id) || other.id == id)&&(identical(other.participantCode, participantCode) || other.participantCode == participantCode)&&(identical(other.experimentName, experimentName) || other.experimentName == experimentName)&&(identical(other.task, task) || other.task == task)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.origin, origin) || other.origin == origin)&&(identical(other.trials, trials) || other.trials == trials)&&(identical(other.correct, correct) || other.correct == correct)&&(identical(other.missed, missed) || other.missed == missed)&&(identical(other.falseStarts, falseStarts) || other.falseStarts == falseStarts)&&const DeepCollectionEquality().equals(other.reactionTimesMs, _reactionTimesMs)&&(identical(other.movementAccuracyPct, movementAccuracyPct) || other.movementAccuracyPct == movementAccuracyPct)&&(identical(other.stabilityPct, stabilityPct) || other.stabilityPct == stabilityPct)&&(identical(other.movementDurationMs, movementDurationMs) || other.movementDurationMs == movementDurationMs));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,participantCode,experimentName,task,startedAt,duration,origin,trials,correct,missed,falseStarts,const DeepCollectionEquality().hash(_reactionTimesMs),movementAccuracyPct,stabilityPct,movementDurationMs);
}

@override
String toString() {
    return 'SessionRecord(id: $id, participantCode: $participantCode, experimentName: $experimentName, task: $task, startedAt: $startedAt, duration: $duration, origin: $origin, trials: $trials, correct: $correct, missed: $missed, falseStarts: $falseStarts, reactionTimesMs: $reactionTimesMs, movementAccuracyPct: $movementAccuracyPct, stabilityPct: $stabilityPct, movementDurationMs: $movementDurationMs)';
}


}

/// @nodoc
abstract mixin class _$SessionRecordCopyWith<$Res> implements $SessionRecordCopyWith<$Res> {
  factory _$SessionRecordCopyWith(_SessionRecord value, $Res Function(_SessionRecord) _then) = __$SessionRecordCopyWithImpl;
@override @useResult
$Res call({
 String id, String participantCode, String experimentName, TaskKind task, DateTime startedAt, Duration duration, DataOrigin origin, int trials, int correct, int missed, int falseStarts, List<double> reactionTimesMs, double? movementAccuracyPct, double? stabilityPct, double? movementDurationMs
});




}
/// @nodoc
class __$SessionRecordCopyWithImpl<$Res>
    implements _$SessionRecordCopyWith<$Res> {
  __$SessionRecordCopyWithImpl(this._self, this._then);

  final _SessionRecord _self;
  final $Res Function(_SessionRecord) _then;

/// Create a copy of SessionRecord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? participantCode = null,Object? experimentName = null,Object? task = null,Object? startedAt = null,Object? duration = null,Object? origin = null,Object? trials = null,Object? correct = null,Object? missed = null,Object? falseStarts = null,Object? reactionTimesMs = null,Object? movementAccuracyPct = freezed,Object? stabilityPct = freezed,Object? movementDurationMs = freezed,}) {
  return _then(_SessionRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,participantCode: null == participantCode ? _self.participantCode : participantCode // ignore: cast_nullable_to_non_nullable
as String,experimentName: null == experimentName ? _self.experimentName : experimentName // ignore: cast_nullable_to_non_nullable
as String,task: null == task ? _self.task : task // ignore: cast_nullable_to_non_nullable
as TaskKind,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,duration: null == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration,origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as DataOrigin,trials: null == trials ? _self.trials : trials // ignore: cast_nullable_to_non_nullable
as int,correct: null == correct ? _self.correct : correct // ignore: cast_nullable_to_non_nullable
as int,missed: null == missed ? _self.missed : missed // ignore: cast_nullable_to_non_nullable
as int,falseStarts: null == falseStarts ? _self.falseStarts : falseStarts // ignore: cast_nullable_to_non_nullable
as int,reactionTimesMs: null == reactionTimesMs ? _self._reactionTimesMs : reactionTimesMs // ignore: cast_nullable_to_non_nullable
as List<double>,movementAccuracyPct: freezed == movementAccuracyPct ? _self.movementAccuracyPct : movementAccuracyPct // ignore: cast_nullable_to_non_nullable
as double?,stabilityPct: freezed == stabilityPct ? _self.stabilityPct : stabilityPct // ignore: cast_nullable_to_non_nullable
as double?,movementDurationMs: freezed == movementDurationMs ? _self.movementDurationMs : movementDurationMs // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

/// @nodoc
mixin _$ParticipantSummary {

 String get code; DateTime get createdAt; DataOrigin get origin; String? get ageGroup;
/// Create a copy of ParticipantSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ParticipantSummaryCopyWith<ParticipantSummary> get copyWith => _$ParticipantSummaryCopyWithImpl<ParticipantSummary>(this as ParticipantSummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ParticipantSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ParticipantSummary&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.origin, _this.origin) || other.origin == _this.origin)&&(identical(other.ageGroup, _this.ageGroup) || other.ageGroup == _this.ageGroup));
}


@override
int get hashCode {
  final _this = this as ParticipantSummary;
  return Object.hash(runtimeType,_this.code,_this.createdAt,_this.origin,_this.ageGroup);
}

@override
String toString() {
  final _this = this as ParticipantSummary;
  return 'ParticipantSummary(code: ${_this.code}, createdAt: ${_this.createdAt}, origin: ${_this.origin}, ageGroup: ${_this.ageGroup})';
}


}

/// @nodoc
abstract mixin class $ParticipantSummaryCopyWith<$Res>  {
  factory $ParticipantSummaryCopyWith(ParticipantSummary value, $Res Function(ParticipantSummary) _then) = _$ParticipantSummaryCopyWithImpl;
@useResult
$Res call({
 String code, DateTime createdAt, DataOrigin origin, String? ageGroup
});




}
/// @nodoc
class _$ParticipantSummaryCopyWithImpl<$Res>
    implements $ParticipantSummaryCopyWith<$Res> {
  _$ParticipantSummaryCopyWithImpl(this._self, this._then);

  final ParticipantSummary _self;
  final $Res Function(ParticipantSummary) _then;

/// Create a copy of ParticipantSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? createdAt = null,Object? origin = null,Object? ageGroup = freezed,}) {
  return _then(ParticipantSummary(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as DataOrigin,ageGroup: freezed == ageGroup ? _self.ageGroup : ageGroup // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ParticipantSummary].
extension ParticipantSummaryPatterns on ParticipantSummary {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ParticipantSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ParticipantSummary() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ParticipantSummary value)  $default,){
final _that = this;
switch (_that) {
case _ParticipantSummary():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ParticipantSummary value)?  $default,){
final _that = this;
switch (_that) {
case _ParticipantSummary() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code,  DateTime createdAt,  DataOrigin origin,  String? ageGroup)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ParticipantSummary() when $default != null:
return $default(_that.code,_that.createdAt,_that.origin,_that.ageGroup);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code,  DateTime createdAt,  DataOrigin origin,  String? ageGroup)  $default,) {final _that = this;
switch (_that) {
case _ParticipantSummary():
return $default(_that.code,_that.createdAt,_that.origin,_that.ageGroup);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code,  DateTime createdAt,  DataOrigin origin,  String? ageGroup)?  $default,) {final _that = this;
switch (_that) {
case _ParticipantSummary() when $default != null:
return $default(_that.code,_that.createdAt,_that.origin,_that.ageGroup);case _:
  return null;

}
}

}

/// @nodoc


class _ParticipantSummary implements ParticipantSummary {
  const _ParticipantSummary({required this.code, required this.createdAt, required this.origin, this.ageGroup});
  

@override final  String code;
@override final  DateTime createdAt;
@override final  DataOrigin origin;
@override final  String? ageGroup;

/// Create a copy of ParticipantSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ParticipantSummaryCopyWith<_ParticipantSummary> get copyWith => __$ParticipantSummaryCopyWithImpl<_ParticipantSummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ParticipantSummary&&(identical(other.code, code) || other.code == code)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.origin, origin) || other.origin == origin)&&(identical(other.ageGroup, ageGroup) || other.ageGroup == ageGroup));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,createdAt,origin,ageGroup);
}

@override
String toString() {
    return 'ParticipantSummary(code: $code, createdAt: $createdAt, origin: $origin, ageGroup: $ageGroup)';
}


}

/// @nodoc
abstract mixin class _$ParticipantSummaryCopyWith<$Res> implements $ParticipantSummaryCopyWith<$Res> {
  factory _$ParticipantSummaryCopyWith(_ParticipantSummary value, $Res Function(_ParticipantSummary) _then) = __$ParticipantSummaryCopyWithImpl;
@override @useResult
$Res call({
 String code, DateTime createdAt, DataOrigin origin, String? ageGroup
});




}
/// @nodoc
class __$ParticipantSummaryCopyWithImpl<$Res>
    implements _$ParticipantSummaryCopyWith<$Res> {
  __$ParticipantSummaryCopyWithImpl(this._self, this._then);

  final _ParticipantSummary _self;
  final $Res Function(_ParticipantSummary) _then;

/// Create a copy of ParticipantSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? createdAt = null,Object? origin = null,Object? ageGroup = freezed,}) {
  return _then(_ParticipantSummary(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as DataOrigin,ageGroup: freezed == ageGroup ? _self.ageGroup : ageGroup // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
