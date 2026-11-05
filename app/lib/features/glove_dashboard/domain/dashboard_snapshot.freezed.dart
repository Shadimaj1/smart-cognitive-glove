// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'dashboard_snapshot.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PeriodMetric {

 double? get current; double? get previous;
/// Create a copy of PeriodMetric
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PeriodMetricCopyWith<PeriodMetric> get copyWith => _$PeriodMetricCopyWithImpl<PeriodMetric>(this as PeriodMetric, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PeriodMetric;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PeriodMetric&&(identical(other.current, _this.current) || other.current == _this.current)&&(identical(other.previous, _this.previous) || other.previous == _this.previous));
}


@override
int get hashCode {
  final _this = this as PeriodMetric;
  return Object.hash(runtimeType,_this.current,_this.previous);
}

@override
String toString() {
  final _this = this as PeriodMetric;
  return 'PeriodMetric(current: ${_this.current}, previous: ${_this.previous})';
}


}

/// @nodoc
abstract mixin class $PeriodMetricCopyWith<$Res>  {
  factory $PeriodMetricCopyWith(PeriodMetric value, $Res Function(PeriodMetric) _then) = _$PeriodMetricCopyWithImpl;
@useResult
$Res call({
 double? current, double? previous
});




}
/// @nodoc
class _$PeriodMetricCopyWithImpl<$Res>
    implements $PeriodMetricCopyWith<$Res> {
  _$PeriodMetricCopyWithImpl(this._self, this._then);

  final PeriodMetric _self;
  final $Res Function(PeriodMetric) _then;

/// Create a copy of PeriodMetric
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? current = freezed,Object? previous = freezed,}) {
  return _then(PeriodMetric(
current: freezed == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as double?,previous: freezed == previous ? _self.previous : previous // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [PeriodMetric].
extension PeriodMetricPatterns on PeriodMetric {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PeriodMetric value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PeriodMetric() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PeriodMetric value)  $default,){
final _that = this;
switch (_that) {
case _PeriodMetric():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PeriodMetric value)?  $default,){
final _that = this;
switch (_that) {
case _PeriodMetric() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double? current,  double? previous)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PeriodMetric() when $default != null:
return $default(_that.current,_that.previous);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double? current,  double? previous)  $default,) {final _that = this;
switch (_that) {
case _PeriodMetric():
return $default(_that.current,_that.previous);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double? current,  double? previous)?  $default,) {final _that = this;
switch (_that) {
case _PeriodMetric() when $default != null:
return $default(_that.current,_that.previous);case _:
  return null;

}
}

}

/// @nodoc


class _PeriodMetric extends PeriodMetric {
  const _PeriodMetric({this.current, this.previous}): super._();
  

@override final  double? current;
@override final  double? previous;

/// Create a copy of PeriodMetric
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PeriodMetricCopyWith<_PeriodMetric> get copyWith => __$PeriodMetricCopyWithImpl<_PeriodMetric>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PeriodMetric&&(identical(other.current, current) || other.current == current)&&(identical(other.previous, previous) || other.previous == previous));
}


@override
int get hashCode {
    return Object.hash(runtimeType,current,previous);
}

@override
String toString() {
    return 'PeriodMetric(current: $current, previous: $previous)';
}


}

/// @nodoc
abstract mixin class _$PeriodMetricCopyWith<$Res> implements $PeriodMetricCopyWith<$Res> {
  factory _$PeriodMetricCopyWith(_PeriodMetric value, $Res Function(_PeriodMetric) _then) = __$PeriodMetricCopyWithImpl;
@override @useResult
$Res call({
 double? current, double? previous
});




}
/// @nodoc
class __$PeriodMetricCopyWithImpl<$Res>
    implements _$PeriodMetricCopyWith<$Res> {
  __$PeriodMetricCopyWithImpl(this._self, this._then);

  final _PeriodMetric _self;
  final $Res Function(_PeriodMetric) _then;

/// Create a copy of PeriodMetric
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? current = freezed,Object? previous = freezed,}) {
  return _then(_PeriodMetric(
current: freezed == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as double?,previous: freezed == previous ? _self.previous : previous // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

/// @nodoc
mixin _$TrendPoint {

 DateTime get day; double get value;
/// Create a copy of TrendPoint
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TrendPointCopyWith<TrendPoint> get copyWith => _$TrendPointCopyWithImpl<TrendPoint>(this as TrendPoint, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TrendPoint;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TrendPoint&&(identical(other.day, _this.day) || other.day == _this.day)&&(identical(other.value, _this.value) || other.value == _this.value));
}


@override
int get hashCode {
  final _this = this as TrendPoint;
  return Object.hash(runtimeType,_this.day,_this.value);
}

@override
String toString() {
  final _this = this as TrendPoint;
  return 'TrendPoint(day: ${_this.day}, value: ${_this.value})';
}


}

/// @nodoc
abstract mixin class $TrendPointCopyWith<$Res>  {
  factory $TrendPointCopyWith(TrendPoint value, $Res Function(TrendPoint) _then) = _$TrendPointCopyWithImpl;
@useResult
$Res call({
 DateTime day, double value
});




}
/// @nodoc
class _$TrendPointCopyWithImpl<$Res>
    implements $TrendPointCopyWith<$Res> {
  _$TrendPointCopyWithImpl(this._self, this._then);

  final TrendPoint _self;
  final $Res Function(TrendPoint) _then;

/// Create a copy of TrendPoint
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? day = null,Object? value = null,}) {
  return _then(TrendPoint(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as DateTime,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [TrendPoint].
extension TrendPointPatterns on TrendPoint {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TrendPoint value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TrendPoint() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TrendPoint value)  $default,){
final _that = this;
switch (_that) {
case _TrendPoint():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TrendPoint value)?  $default,){
final _that = this;
switch (_that) {
case _TrendPoint() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime day,  double value)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TrendPoint() when $default != null:
return $default(_that.day,_that.value);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime day,  double value)  $default,) {final _that = this;
switch (_that) {
case _TrendPoint():
return $default(_that.day,_that.value);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime day,  double value)?  $default,) {final _that = this;
switch (_that) {
case _TrendPoint() when $default != null:
return $default(_that.day,_that.value);case _:
  return null;

}
}

}

/// @nodoc


class _TrendPoint implements TrendPoint {
  const _TrendPoint({required this.day, required this.value});
  

@override final  DateTime day;
@override final  double value;

/// Create a copy of TrendPoint
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TrendPointCopyWith<_TrendPoint> get copyWith => __$TrendPointCopyWithImpl<_TrendPoint>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TrendPoint&&(identical(other.day, day) || other.day == day)&&(identical(other.value, value) || other.value == value));
}


@override
int get hashCode {
    return Object.hash(runtimeType,day,value);
}

@override
String toString() {
    return 'TrendPoint(day: $day, value: $value)';
}


}

/// @nodoc
abstract mixin class _$TrendPointCopyWith<$Res> implements $TrendPointCopyWith<$Res> {
  factory _$TrendPointCopyWith(_TrendPoint value, $Res Function(_TrendPoint) _then) = __$TrendPointCopyWithImpl;
@override @useResult
$Res call({
 DateTime day, double value
});




}
/// @nodoc
class __$TrendPointCopyWithImpl<$Res>
    implements _$TrendPointCopyWith<$Res> {
  __$TrendPointCopyWithImpl(this._self, this._then);

  final _TrendPoint _self;
  final $Res Function(_TrendPoint) _then;

/// Create a copy of TrendPoint
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? day = null,Object? value = null,}) {
  return _then(_TrendPoint(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as DateTime,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc
mixin _$DashboardSnapshot {

 DataOrigin get origin; DashboardRange get range; DateTime get periodStart; DateTime get periodEnd; int get totalParticipants; int get totalExperiments; int get sessionsInPeriod; int get sessionsAllTime; PeriodMetric get meanReactionMs; PeriodMetric get medianReactionMs; PeriodMetric get reactionSdMs; PeriodMetric get accuracyPct; PeriodMetric get movementAccuracyPct; PeriodMetric get stabilityPct; List<TrendPoint> get reactionTrend; List<TrendPoint> get accuracyTrend; List<TrendPoint> get movementAccuracyTrend; List<TrendPoint> get stabilityTrend;/// Most recent sessions in the period, oldest first (for the bar chart).
 List<SessionRecord> get sessionPerformance;/// Most recent sessions, newest first.
 List<SessionRecord> get recentSessions;/// Most recently added participants, newest first.
 List<ParticipantSummary> get recentParticipants;/// All-time session count per participant code.
 Map<String, int> get sessionCountByParticipant;
/// Create a copy of DashboardSnapshot
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DashboardSnapshotCopyWith<DashboardSnapshot> get copyWith => _$DashboardSnapshotCopyWithImpl<DashboardSnapshot>(this as DashboardSnapshot, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DashboardSnapshot;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DashboardSnapshot&&(identical(other.origin, _this.origin) || other.origin == _this.origin)&&(identical(other.range, _this.range) || other.range == _this.range)&&(identical(other.periodStart, _this.periodStart) || other.periodStart == _this.periodStart)&&(identical(other.periodEnd, _this.periodEnd) || other.periodEnd == _this.periodEnd)&&(identical(other.totalParticipants, _this.totalParticipants) || other.totalParticipants == _this.totalParticipants)&&(identical(other.totalExperiments, _this.totalExperiments) || other.totalExperiments == _this.totalExperiments)&&(identical(other.sessionsInPeriod, _this.sessionsInPeriod) || other.sessionsInPeriod == _this.sessionsInPeriod)&&(identical(other.sessionsAllTime, _this.sessionsAllTime) || other.sessionsAllTime == _this.sessionsAllTime)&&(identical(other.meanReactionMs, _this.meanReactionMs) || other.meanReactionMs == _this.meanReactionMs)&&(identical(other.medianReactionMs, _this.medianReactionMs) || other.medianReactionMs == _this.medianReactionMs)&&(identical(other.reactionSdMs, _this.reactionSdMs) || other.reactionSdMs == _this.reactionSdMs)&&(identical(other.accuracyPct, _this.accuracyPct) || other.accuracyPct == _this.accuracyPct)&&(identical(other.movementAccuracyPct, _this.movementAccuracyPct) || other.movementAccuracyPct == _this.movementAccuracyPct)&&(identical(other.stabilityPct, _this.stabilityPct) || other.stabilityPct == _this.stabilityPct)&&const DeepCollectionEquality().equals(other.reactionTrend, _this.reactionTrend)&&const DeepCollectionEquality().equals(other.accuracyTrend, _this.accuracyTrend)&&const DeepCollectionEquality().equals(other.movementAccuracyTrend, _this.movementAccuracyTrend)&&const DeepCollectionEquality().equals(other.stabilityTrend, _this.stabilityTrend)&&const DeepCollectionEquality().equals(other.sessionPerformance, _this.sessionPerformance)&&const DeepCollectionEquality().equals(other.recentSessions, _this.recentSessions)&&const DeepCollectionEquality().equals(other.recentParticipants, _this.recentParticipants)&&const DeepCollectionEquality().equals(other.sessionCountByParticipant, _this.sessionCountByParticipant));
}


@override
int get hashCode {
  final _this = this as DashboardSnapshot;
  return Object.hashAll([runtimeType,_this.origin,_this.range,_this.periodStart,_this.periodEnd,_this.totalParticipants,_this.totalExperiments,_this.sessionsInPeriod,_this.sessionsAllTime,_this.meanReactionMs,_this.medianReactionMs,_this.reactionSdMs,_this.accuracyPct,_this.movementAccuracyPct,_this.stabilityPct,const DeepCollectionEquality().hash(_this.reactionTrend),const DeepCollectionEquality().hash(_this.accuracyTrend),const DeepCollectionEquality().hash(_this.movementAccuracyTrend),const DeepCollectionEquality().hash(_this.stabilityTrend),const DeepCollectionEquality().hash(_this.sessionPerformance),const DeepCollectionEquality().hash(_this.recentSessions),const DeepCollectionEquality().hash(_this.recentParticipants),const DeepCollectionEquality().hash(_this.sessionCountByParticipant)]);
}

@override
String toString() {
  final _this = this as DashboardSnapshot;
  return 'DashboardSnapshot(origin: ${_this.origin}, range: ${_this.range}, periodStart: ${_this.periodStart}, periodEnd: ${_this.periodEnd}, totalParticipants: ${_this.totalParticipants}, totalExperiments: ${_this.totalExperiments}, sessionsInPeriod: ${_this.sessionsInPeriod}, sessionsAllTime: ${_this.sessionsAllTime}, meanReactionMs: ${_this.meanReactionMs}, medianReactionMs: ${_this.medianReactionMs}, reactionSdMs: ${_this.reactionSdMs}, accuracyPct: ${_this.accuracyPct}, movementAccuracyPct: ${_this.movementAccuracyPct}, stabilityPct: ${_this.stabilityPct}, reactionTrend: ${_this.reactionTrend}, accuracyTrend: ${_this.accuracyTrend}, movementAccuracyTrend: ${_this.movementAccuracyTrend}, stabilityTrend: ${_this.stabilityTrend}, sessionPerformance: ${_this.sessionPerformance}, recentSessions: ${_this.recentSessions}, recentParticipants: ${_this.recentParticipants}, sessionCountByParticipant: ${_this.sessionCountByParticipant})';
}


}

/// @nodoc
abstract mixin class $DashboardSnapshotCopyWith<$Res>  {
  factory $DashboardSnapshotCopyWith(DashboardSnapshot value, $Res Function(DashboardSnapshot) _then) = _$DashboardSnapshotCopyWithImpl;
@useResult
$Res call({
 DataOrigin origin, DashboardRange range, DateTime periodStart, DateTime periodEnd, int totalParticipants, int totalExperiments, int sessionsInPeriod, int sessionsAllTime, PeriodMetric meanReactionMs, PeriodMetric medianReactionMs, PeriodMetric reactionSdMs, PeriodMetric accuracyPct, PeriodMetric movementAccuracyPct, PeriodMetric stabilityPct, List<TrendPoint> reactionTrend, List<TrendPoint> accuracyTrend, List<TrendPoint> movementAccuracyTrend, List<TrendPoint> stabilityTrend, List<SessionRecord> sessionPerformance, List<SessionRecord> recentSessions, List<ParticipantSummary> recentParticipants, Map<String, int> sessionCountByParticipant
});


$PeriodMetricCopyWith<$Res> get meanReactionMs;$PeriodMetricCopyWith<$Res> get medianReactionMs;$PeriodMetricCopyWith<$Res> get reactionSdMs;$PeriodMetricCopyWith<$Res> get accuracyPct;$PeriodMetricCopyWith<$Res> get movementAccuracyPct;$PeriodMetricCopyWith<$Res> get stabilityPct;

}
/// @nodoc
class _$DashboardSnapshotCopyWithImpl<$Res>
    implements $DashboardSnapshotCopyWith<$Res> {
  _$DashboardSnapshotCopyWithImpl(this._self, this._then);

  final DashboardSnapshot _self;
  final $Res Function(DashboardSnapshot) _then;

/// Create a copy of DashboardSnapshot
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? origin = null,Object? range = null,Object? periodStart = null,Object? periodEnd = null,Object? totalParticipants = null,Object? totalExperiments = null,Object? sessionsInPeriod = null,Object? sessionsAllTime = null,Object? meanReactionMs = null,Object? medianReactionMs = null,Object? reactionSdMs = null,Object? accuracyPct = null,Object? movementAccuracyPct = null,Object? stabilityPct = null,Object? reactionTrend = null,Object? accuracyTrend = null,Object? movementAccuracyTrend = null,Object? stabilityTrend = null,Object? sessionPerformance = null,Object? recentSessions = null,Object? recentParticipants = null,Object? sessionCountByParticipant = null,}) {
  return _then(DashboardSnapshot(
origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as DataOrigin,range: null == range ? _self.range : range // ignore: cast_nullable_to_non_nullable
as DashboardRange,periodStart: null == periodStart ? _self.periodStart : periodStart // ignore: cast_nullable_to_non_nullable
as DateTime,periodEnd: null == periodEnd ? _self.periodEnd : periodEnd // ignore: cast_nullable_to_non_nullable
as DateTime,totalParticipants: null == totalParticipants ? _self.totalParticipants : totalParticipants // ignore: cast_nullable_to_non_nullable
as int,totalExperiments: null == totalExperiments ? _self.totalExperiments : totalExperiments // ignore: cast_nullable_to_non_nullable
as int,sessionsInPeriod: null == sessionsInPeriod ? _self.sessionsInPeriod : sessionsInPeriod // ignore: cast_nullable_to_non_nullable
as int,sessionsAllTime: null == sessionsAllTime ? _self.sessionsAllTime : sessionsAllTime // ignore: cast_nullable_to_non_nullable
as int,meanReactionMs: null == meanReactionMs ? _self.meanReactionMs : meanReactionMs // ignore: cast_nullable_to_non_nullable
as PeriodMetric,medianReactionMs: null == medianReactionMs ? _self.medianReactionMs : medianReactionMs // ignore: cast_nullable_to_non_nullable
as PeriodMetric,reactionSdMs: null == reactionSdMs ? _self.reactionSdMs : reactionSdMs // ignore: cast_nullable_to_non_nullable
as PeriodMetric,accuracyPct: null == accuracyPct ? _self.accuracyPct : accuracyPct // ignore: cast_nullable_to_non_nullable
as PeriodMetric,movementAccuracyPct: null == movementAccuracyPct ? _self.movementAccuracyPct : movementAccuracyPct // ignore: cast_nullable_to_non_nullable
as PeriodMetric,stabilityPct: null == stabilityPct ? _self.stabilityPct : stabilityPct // ignore: cast_nullable_to_non_nullable
as PeriodMetric,reactionTrend: null == reactionTrend ? _self.reactionTrend : reactionTrend // ignore: cast_nullable_to_non_nullable
as List<TrendPoint>,accuracyTrend: null == accuracyTrend ? _self.accuracyTrend : accuracyTrend // ignore: cast_nullable_to_non_nullable
as List<TrendPoint>,movementAccuracyTrend: null == movementAccuracyTrend ? _self.movementAccuracyTrend : movementAccuracyTrend // ignore: cast_nullable_to_non_nullable
as List<TrendPoint>,stabilityTrend: null == stabilityTrend ? _self.stabilityTrend : stabilityTrend // ignore: cast_nullable_to_non_nullable
as List<TrendPoint>,sessionPerformance: null == sessionPerformance ? _self.sessionPerformance : sessionPerformance // ignore: cast_nullable_to_non_nullable
as List<SessionRecord>,recentSessions: null == recentSessions ? _self.recentSessions : recentSessions // ignore: cast_nullable_to_non_nullable
as List<SessionRecord>,recentParticipants: null == recentParticipants ? _self.recentParticipants : recentParticipants // ignore: cast_nullable_to_non_nullable
as List<ParticipantSummary>,sessionCountByParticipant: null == sessionCountByParticipant ? _self.sessionCountByParticipant : sessionCountByParticipant // ignore: cast_nullable_to_non_nullable
as Map<String, int>,
  ));
}
/// Create a copy of DashboardSnapshot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PeriodMetricCopyWith<$Res> get meanReactionMs {
  
  return $PeriodMetricCopyWith<$Res>(_self.meanReactionMs, (value) {
    return _then(_self.copyWith(meanReactionMs: value));
  });
}/// Create a copy of DashboardSnapshot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PeriodMetricCopyWith<$Res> get medianReactionMs {
  
  return $PeriodMetricCopyWith<$Res>(_self.medianReactionMs, (value) {
    return _then(_self.copyWith(medianReactionMs: value));
  });
}/// Create a copy of DashboardSnapshot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PeriodMetricCopyWith<$Res> get reactionSdMs {
  
  return $PeriodMetricCopyWith<$Res>(_self.reactionSdMs, (value) {
    return _then(_self.copyWith(reactionSdMs: value));
  });
}/// Create a copy of DashboardSnapshot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PeriodMetricCopyWith<$Res> get accuracyPct {
  
  return $PeriodMetricCopyWith<$Res>(_self.accuracyPct, (value) {
    return _then(_self.copyWith(accuracyPct: value));
  });
}/// Create a copy of DashboardSnapshot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PeriodMetricCopyWith<$Res> get movementAccuracyPct {
  
  return $PeriodMetricCopyWith<$Res>(_self.movementAccuracyPct, (value) {
    return _then(_self.copyWith(movementAccuracyPct: value));
  });
}/// Create a copy of DashboardSnapshot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PeriodMetricCopyWith<$Res> get stabilityPct {
  
  return $PeriodMetricCopyWith<$Res>(_self.stabilityPct, (value) {
    return _then(_self.copyWith(stabilityPct: value));
  });
}
}


/// Adds pattern-matching-related methods to [DashboardSnapshot].
extension DashboardSnapshotPatterns on DashboardSnapshot {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DashboardSnapshot value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DashboardSnapshot() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DashboardSnapshot value)  $default,){
final _that = this;
switch (_that) {
case _DashboardSnapshot():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DashboardSnapshot value)?  $default,){
final _that = this;
switch (_that) {
case _DashboardSnapshot() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DataOrigin origin,  DashboardRange range,  DateTime periodStart,  DateTime periodEnd,  int totalParticipants,  int totalExperiments,  int sessionsInPeriod,  int sessionsAllTime,  PeriodMetric meanReactionMs,  PeriodMetric medianReactionMs,  PeriodMetric reactionSdMs,  PeriodMetric accuracyPct,  PeriodMetric movementAccuracyPct,  PeriodMetric stabilityPct,  List<TrendPoint> reactionTrend,  List<TrendPoint> accuracyTrend,  List<TrendPoint> movementAccuracyTrend,  List<TrendPoint> stabilityTrend,  List<SessionRecord> sessionPerformance,  List<SessionRecord> recentSessions,  List<ParticipantSummary> recentParticipants,  Map<String, int> sessionCountByParticipant)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DashboardSnapshot() when $default != null:
return $default(_that.origin,_that.range,_that.periodStart,_that.periodEnd,_that.totalParticipants,_that.totalExperiments,_that.sessionsInPeriod,_that.sessionsAllTime,_that.meanReactionMs,_that.medianReactionMs,_that.reactionSdMs,_that.accuracyPct,_that.movementAccuracyPct,_that.stabilityPct,_that.reactionTrend,_that.accuracyTrend,_that.movementAccuracyTrend,_that.stabilityTrend,_that.sessionPerformance,_that.recentSessions,_that.recentParticipants,_that.sessionCountByParticipant);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DataOrigin origin,  DashboardRange range,  DateTime periodStart,  DateTime periodEnd,  int totalParticipants,  int totalExperiments,  int sessionsInPeriod,  int sessionsAllTime,  PeriodMetric meanReactionMs,  PeriodMetric medianReactionMs,  PeriodMetric reactionSdMs,  PeriodMetric accuracyPct,  PeriodMetric movementAccuracyPct,  PeriodMetric stabilityPct,  List<TrendPoint> reactionTrend,  List<TrendPoint> accuracyTrend,  List<TrendPoint> movementAccuracyTrend,  List<TrendPoint> stabilityTrend,  List<SessionRecord> sessionPerformance,  List<SessionRecord> recentSessions,  List<ParticipantSummary> recentParticipants,  Map<String, int> sessionCountByParticipant)  $default,) {final _that = this;
switch (_that) {
case _DashboardSnapshot():
return $default(_that.origin,_that.range,_that.periodStart,_that.periodEnd,_that.totalParticipants,_that.totalExperiments,_that.sessionsInPeriod,_that.sessionsAllTime,_that.meanReactionMs,_that.medianReactionMs,_that.reactionSdMs,_that.accuracyPct,_that.movementAccuracyPct,_that.stabilityPct,_that.reactionTrend,_that.accuracyTrend,_that.movementAccuracyTrend,_that.stabilityTrend,_that.sessionPerformance,_that.recentSessions,_that.recentParticipants,_that.sessionCountByParticipant);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DataOrigin origin,  DashboardRange range,  DateTime periodStart,  DateTime periodEnd,  int totalParticipants,  int totalExperiments,  int sessionsInPeriod,  int sessionsAllTime,  PeriodMetric meanReactionMs,  PeriodMetric medianReactionMs,  PeriodMetric reactionSdMs,  PeriodMetric accuracyPct,  PeriodMetric movementAccuracyPct,  PeriodMetric stabilityPct,  List<TrendPoint> reactionTrend,  List<TrendPoint> accuracyTrend,  List<TrendPoint> movementAccuracyTrend,  List<TrendPoint> stabilityTrend,  List<SessionRecord> sessionPerformance,  List<SessionRecord> recentSessions,  List<ParticipantSummary> recentParticipants,  Map<String, int> sessionCountByParticipant)?  $default,) {final _that = this;
switch (_that) {
case _DashboardSnapshot() when $default != null:
return $default(_that.origin,_that.range,_that.periodStart,_that.periodEnd,_that.totalParticipants,_that.totalExperiments,_that.sessionsInPeriod,_that.sessionsAllTime,_that.meanReactionMs,_that.medianReactionMs,_that.reactionSdMs,_that.accuracyPct,_that.movementAccuracyPct,_that.stabilityPct,_that.reactionTrend,_that.accuracyTrend,_that.movementAccuracyTrend,_that.stabilityTrend,_that.sessionPerformance,_that.recentSessions,_that.recentParticipants,_that.sessionCountByParticipant);case _:
  return null;

}
}

}

/// @nodoc


class _DashboardSnapshot extends DashboardSnapshot {
  const _DashboardSnapshot({required this.origin, required this.range, required this.periodStart, required this.periodEnd, required this.totalParticipants, required this.totalExperiments, required this.sessionsInPeriod, required this.sessionsAllTime, required this.meanReactionMs, required this.medianReactionMs, required this.reactionSdMs, required this.accuracyPct, required this.movementAccuracyPct, required this.stabilityPct, required  List<TrendPoint> reactionTrend, required  List<TrendPoint> accuracyTrend, required  List<TrendPoint> movementAccuracyTrend, required  List<TrendPoint> stabilityTrend, required  List<SessionRecord> sessionPerformance, required  List<SessionRecord> recentSessions, required  List<ParticipantSummary> recentParticipants, required  Map<String, int> sessionCountByParticipant}): _reactionTrend = reactionTrend,_accuracyTrend = accuracyTrend,_movementAccuracyTrend = movementAccuracyTrend,_stabilityTrend = stabilityTrend,_sessionPerformance = sessionPerformance,_recentSessions = recentSessions,_recentParticipants = recentParticipants,_sessionCountByParticipant = sessionCountByParticipant,super._();
  

@override final  DataOrigin origin;
@override final  DashboardRange range;
@override final  DateTime periodStart;
@override final  DateTime periodEnd;
@override final  int totalParticipants;
@override final  int totalExperiments;
@override final  int sessionsInPeriod;
@override final  int sessionsAllTime;
@override final  PeriodMetric meanReactionMs;
@override final  PeriodMetric medianReactionMs;
@override final  PeriodMetric reactionSdMs;
@override final  PeriodMetric accuracyPct;
@override final  PeriodMetric movementAccuracyPct;
@override final  PeriodMetric stabilityPct;
 final  List<TrendPoint> _reactionTrend;
@override List<TrendPoint> get reactionTrend {
  if (_reactionTrend is EqualUnmodifiableListView) return _reactionTrend;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_reactionTrend);
}

 final  List<TrendPoint> _accuracyTrend;
@override List<TrendPoint> get accuracyTrend {
  if (_accuracyTrend is EqualUnmodifiableListView) return _accuracyTrend;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_accuracyTrend);
}

 final  List<TrendPoint> _movementAccuracyTrend;
@override List<TrendPoint> get movementAccuracyTrend {
  if (_movementAccuracyTrend is EqualUnmodifiableListView) return _movementAccuracyTrend;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_movementAccuracyTrend);
}

 final  List<TrendPoint> _stabilityTrend;
@override List<TrendPoint> get stabilityTrend {
  if (_stabilityTrend is EqualUnmodifiableListView) return _stabilityTrend;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_stabilityTrend);
}

/// Most recent sessions in the period, oldest first (for the bar chart).
 final  List<SessionRecord> _sessionPerformance;
/// Most recent sessions in the period, oldest first (for the bar chart).
@override List<SessionRecord> get sessionPerformance {
  if (_sessionPerformance is EqualUnmodifiableListView) return _sessionPerformance;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sessionPerformance);
}

/// Most recent sessions, newest first.
 final  List<SessionRecord> _recentSessions;
/// Most recent sessions, newest first.
@override List<SessionRecord> get recentSessions {
  if (_recentSessions is EqualUnmodifiableListView) return _recentSessions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recentSessions);
}

/// Most recently added participants, newest first.
 final  List<ParticipantSummary> _recentParticipants;
/// Most recently added participants, newest first.
@override List<ParticipantSummary> get recentParticipants {
  if (_recentParticipants is EqualUnmodifiableListView) return _recentParticipants;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recentParticipants);
}

/// All-time session count per participant code.
 final  Map<String, int> _sessionCountByParticipant;
/// All-time session count per participant code.
@override Map<String, int> get sessionCountByParticipant {
  if (_sessionCountByParticipant is EqualUnmodifiableMapView) return _sessionCountByParticipant;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_sessionCountByParticipant);
}


/// Create a copy of DashboardSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DashboardSnapshotCopyWith<_DashboardSnapshot> get copyWith => __$DashboardSnapshotCopyWithImpl<_DashboardSnapshot>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DashboardSnapshot&&(identical(other.origin, origin) || other.origin == origin)&&(identical(other.range, range) || other.range == range)&&(identical(other.periodStart, periodStart) || other.periodStart == periodStart)&&(identical(other.periodEnd, periodEnd) || other.periodEnd == periodEnd)&&(identical(other.totalParticipants, totalParticipants) || other.totalParticipants == totalParticipants)&&(identical(other.totalExperiments, totalExperiments) || other.totalExperiments == totalExperiments)&&(identical(other.sessionsInPeriod, sessionsInPeriod) || other.sessionsInPeriod == sessionsInPeriod)&&(identical(other.sessionsAllTime, sessionsAllTime) || other.sessionsAllTime == sessionsAllTime)&&(identical(other.meanReactionMs, meanReactionMs) || other.meanReactionMs == meanReactionMs)&&(identical(other.medianReactionMs, medianReactionMs) || other.medianReactionMs == medianReactionMs)&&(identical(other.reactionSdMs, reactionSdMs) || other.reactionSdMs == reactionSdMs)&&(identical(other.accuracyPct, accuracyPct) || other.accuracyPct == accuracyPct)&&(identical(other.movementAccuracyPct, movementAccuracyPct) || other.movementAccuracyPct == movementAccuracyPct)&&(identical(other.stabilityPct, stabilityPct) || other.stabilityPct == stabilityPct)&&const DeepCollectionEquality().equals(other.reactionTrend, _reactionTrend)&&const DeepCollectionEquality().equals(other.accuracyTrend, _accuracyTrend)&&const DeepCollectionEquality().equals(other.movementAccuracyTrend, _movementAccuracyTrend)&&const DeepCollectionEquality().equals(other.stabilityTrend, _stabilityTrend)&&const DeepCollectionEquality().equals(other.sessionPerformance, _sessionPerformance)&&const DeepCollectionEquality().equals(other.recentSessions, _recentSessions)&&const DeepCollectionEquality().equals(other.recentParticipants, _recentParticipants)&&const DeepCollectionEquality().equals(other.sessionCountByParticipant, _sessionCountByParticipant));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,origin,range,periodStart,periodEnd,totalParticipants,totalExperiments,sessionsInPeriod,sessionsAllTime,meanReactionMs,medianReactionMs,reactionSdMs,accuracyPct,movementAccuracyPct,stabilityPct,const DeepCollectionEquality().hash(_reactionTrend),const DeepCollectionEquality().hash(_accuracyTrend),const DeepCollectionEquality().hash(_movementAccuracyTrend),const DeepCollectionEquality().hash(_stabilityTrend),const DeepCollectionEquality().hash(_sessionPerformance),const DeepCollectionEquality().hash(_recentSessions),const DeepCollectionEquality().hash(_recentParticipants),const DeepCollectionEquality().hash(_sessionCountByParticipant)]);
}

@override
String toString() {
    return 'DashboardSnapshot(origin: $origin, range: $range, periodStart: $periodStart, periodEnd: $periodEnd, totalParticipants: $totalParticipants, totalExperiments: $totalExperiments, sessionsInPeriod: $sessionsInPeriod, sessionsAllTime: $sessionsAllTime, meanReactionMs: $meanReactionMs, medianReactionMs: $medianReactionMs, reactionSdMs: $reactionSdMs, accuracyPct: $accuracyPct, movementAccuracyPct: $movementAccuracyPct, stabilityPct: $stabilityPct, reactionTrend: $reactionTrend, accuracyTrend: $accuracyTrend, movementAccuracyTrend: $movementAccuracyTrend, stabilityTrend: $stabilityTrend, sessionPerformance: $sessionPerformance, recentSessions: $recentSessions, recentParticipants: $recentParticipants, sessionCountByParticipant: $sessionCountByParticipant)';
}


}

/// @nodoc
abstract mixin class _$DashboardSnapshotCopyWith<$Res> implements $DashboardSnapshotCopyWith<$Res> {
  factory _$DashboardSnapshotCopyWith(_DashboardSnapshot value, $Res Function(_DashboardSnapshot) _then) = __$DashboardSnapshotCopyWithImpl;
@override @useResult
$Res call({
 DataOrigin origin, DashboardRange range, DateTime periodStart, DateTime periodEnd, int totalParticipants, int totalExperiments, int sessionsInPeriod, int sessionsAllTime, PeriodMetric meanReactionMs, PeriodMetric medianReactionMs, PeriodMetric reactionSdMs, PeriodMetric accuracyPct, PeriodMetric movementAccuracyPct, PeriodMetric stabilityPct, List<TrendPoint> reactionTrend, List<TrendPoint> accuracyTrend, List<TrendPoint> movementAccuracyTrend, List<TrendPoint> stabilityTrend, List<SessionRecord> sessionPerformance, List<SessionRecord> recentSessions, List<ParticipantSummary> recentParticipants, Map<String, int> sessionCountByParticipant
});


@override $PeriodMetricCopyWith<$Res> get meanReactionMs;@override $PeriodMetricCopyWith<$Res> get medianReactionMs;@override $PeriodMetricCopyWith<$Res> get reactionSdMs;@override $PeriodMetricCopyWith<$Res> get accuracyPct;@override $PeriodMetricCopyWith<$Res> get movementAccuracyPct;@override $PeriodMetricCopyWith<$Res> get stabilityPct;

}
/// @nodoc
class __$DashboardSnapshotCopyWithImpl<$Res>
    implements _$DashboardSnapshotCopyWith<$Res> {
  __$DashboardSnapshotCopyWithImpl(this._self, this._then);

  final _DashboardSnapshot _self;
  final $Res Function(_DashboardSnapshot) _then;

/// Create a copy of DashboardSnapshot
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? origin = null,Object? range = null,Object? periodStart = null,Object? periodEnd = null,Object? totalParticipants = null,Object? totalExperiments = null,Object? sessionsInPeriod = null,Object? sessionsAllTime = null,Object? meanReactionMs = null,Object? medianReactionMs = null,Object? reactionSdMs = null,Object? accuracyPct = null,Object? movementAccuracyPct = null,Object? stabilityPct = null,Object? reactionTrend = null,Object? accuracyTrend = null,Object? movementAccuracyTrend = null,Object? stabilityTrend = null,Object? sessionPerformance = null,Object? recentSessions = null,Object? recentParticipants = null,Object? sessionCountByParticipant = null,}) {
  return _then(_DashboardSnapshot(
origin: null == origin ? _self.origin : origin // ignore: cast_nullable_to_non_nullable
as DataOrigin,range: null == range ? _self.range : range // ignore: cast_nullable_to_non_nullable
as DashboardRange,periodStart: null == periodStart ? _self.periodStart : periodStart // ignore: cast_nullable_to_non_nullable
as DateTime,periodEnd: null == periodEnd ? _self.periodEnd : periodEnd // ignore: cast_nullable_to_non_nullable
as DateTime,totalParticipants: null == totalParticipants ? _self.totalParticipants : totalParticipants // ignore: cast_nullable_to_non_nullable
as int,totalExperiments: null == totalExperiments ? _self.totalExperiments : totalExperiments // ignore: cast_nullable_to_non_nullable
as int,sessionsInPeriod: null == sessionsInPeriod ? _self.sessionsInPeriod : sessionsInPeriod // ignore: cast_nullable_to_non_nullable
as int,sessionsAllTime: null == sessionsAllTime ? _self.sessionsAllTime : sessionsAllTime // ignore: cast_nullable_to_non_nullable
as int,meanReactionMs: null == meanReactionMs ? _self.meanReactionMs : meanReactionMs // ignore: cast_nullable_to_non_nullable
as PeriodMetric,medianReactionMs: null == medianReactionMs ? _self.medianReactionMs : medianReactionMs // ignore: cast_nullable_to_non_nullable
as PeriodMetric,reactionSdMs: null == reactionSdMs ? _self.reactionSdMs : reactionSdMs // ignore: cast_nullable_to_non_nullable
as PeriodMetric,accuracyPct: null == accuracyPct ? _self.accuracyPct : accuracyPct // ignore: cast_nullable_to_non_nullable
as PeriodMetric,movementAccuracyPct: null == movementAccuracyPct ? _self.movementAccuracyPct : movementAccuracyPct // ignore: cast_nullable_to_non_nullable
as PeriodMetric,stabilityPct: null == stabilityPct ? _self.stabilityPct : stabilityPct // ignore: cast_nullable_to_non_nullable
as PeriodMetric,reactionTrend: null == reactionTrend ? _self._reactionTrend : reactionTrend // ignore: cast_nullable_to_non_nullable
as List<TrendPoint>,accuracyTrend: null == accuracyTrend ? _self._accuracyTrend : accuracyTrend // ignore: cast_nullable_to_non_nullable
as List<TrendPoint>,movementAccuracyTrend: null == movementAccuracyTrend ? _self._movementAccuracyTrend : movementAccuracyTrend // ignore: cast_nullable_to_non_nullable
as List<TrendPoint>,stabilityTrend: null == stabilityTrend ? _self._stabilityTrend : stabilityTrend // ignore: cast_nullable_to_non_nullable
as List<TrendPoint>,sessionPerformance: null == sessionPerformance ? _self._sessionPerformance : sessionPerformance // ignore: cast_nullable_to_non_nullable
as List<SessionRecord>,recentSessions: null == recentSessions ? _self._recentSessions : recentSessions // ignore: cast_nullable_to_non_nullable
as List<SessionRecord>,recentParticipants: null == recentParticipants ? _self._recentParticipants : recentParticipants // ignore: cast_nullable_to_non_nullable
as List<ParticipantSummary>,sessionCountByParticipant: null == sessionCountByParticipant ? _self._sessionCountByParticipant : sessionCountByParticipant // ignore: cast_nullable_to_non_nullable
as Map<String, int>,
  ));
}

/// Create a copy of DashboardSnapshot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PeriodMetricCopyWith<$Res> get meanReactionMs {
  
  return $PeriodMetricCopyWith<$Res>(_self.meanReactionMs, (value) {
    return _then(_self.copyWith(meanReactionMs: value));
  });
}/// Create a copy of DashboardSnapshot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PeriodMetricCopyWith<$Res> get medianReactionMs {
  
  return $PeriodMetricCopyWith<$Res>(_self.medianReactionMs, (value) {
    return _then(_self.copyWith(medianReactionMs: value));
  });
}/// Create a copy of DashboardSnapshot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PeriodMetricCopyWith<$Res> get reactionSdMs {
  
  return $PeriodMetricCopyWith<$Res>(_self.reactionSdMs, (value) {
    return _then(_self.copyWith(reactionSdMs: value));
  });
}/// Create a copy of DashboardSnapshot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PeriodMetricCopyWith<$Res> get accuracyPct {
  
  return $PeriodMetricCopyWith<$Res>(_self.accuracyPct, (value) {
    return _then(_self.copyWith(accuracyPct: value));
  });
}/// Create a copy of DashboardSnapshot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PeriodMetricCopyWith<$Res> get movementAccuracyPct {
  
  return $PeriodMetricCopyWith<$Res>(_self.movementAccuracyPct, (value) {
    return _then(_self.copyWith(movementAccuracyPct: value));
  });
}/// Create a copy of DashboardSnapshot
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PeriodMetricCopyWith<$Res> get stabilityPct {
  
  return $PeriodMetricCopyWith<$Res>(_self.stabilityPct, (value) {
    return _then(_self.copyWith(stabilityPct: value));
  });
}
}

// dart format on
