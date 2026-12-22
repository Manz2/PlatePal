// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cooking_timer.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CookingTimer {

 DateTime get endsAt;/// Verbleibende Zeit, auf ganze Sekunden aufgerundet.
 Duration get remaining;
/// Create a copy of CookingTimer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CookingTimerCopyWith<CookingTimer> get copyWith => _$CookingTimerCopyWithImpl<CookingTimer>(this as CookingTimer, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CookingTimer;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CookingTimer&&(identical(other.endsAt, _this.endsAt) || other.endsAt == _this.endsAt)&&(identical(other.remaining, _this.remaining) || other.remaining == _this.remaining));
}


@override
int get hashCode {
  final _this = this as CookingTimer;
  return Object.hash(runtimeType,_this.endsAt,_this.remaining);
}

@override
String toString() {
  final _this = this as CookingTimer;
  return 'CookingTimer(endsAt: ${_this.endsAt}, remaining: ${_this.remaining})';
}


}

/// @nodoc
abstract mixin class $CookingTimerCopyWith<$Res>  {
  factory $CookingTimerCopyWith(CookingTimer value, $Res Function(CookingTimer) _then) = _$CookingTimerCopyWithImpl;
@useResult
$Res call({
 DateTime endsAt, Duration remaining
});




}
/// @nodoc
class _$CookingTimerCopyWithImpl<$Res>
    implements $CookingTimerCopyWith<$Res> {
  _$CookingTimerCopyWithImpl(this._self, this._then);

  final CookingTimer _self;
  final $Res Function(CookingTimer) _then;

/// Create a copy of CookingTimer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? endsAt = null,Object? remaining = null,}) {
  return _then(CookingTimer(
endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as Duration,
  ));
}

}


/// Adds pattern-matching-related methods to [CookingTimer].
extension CookingTimerPatterns on CookingTimer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CookingTimer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CookingTimer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CookingTimer value)  $default,){
final _that = this;
switch (_that) {
case _CookingTimer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CookingTimer value)?  $default,){
final _that = this;
switch (_that) {
case _CookingTimer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime endsAt,  Duration remaining)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CookingTimer() when $default != null:
return $default(_that.endsAt,_that.remaining);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime endsAt,  Duration remaining)  $default,) {final _that = this;
switch (_that) {
case _CookingTimer():
return $default(_that.endsAt,_that.remaining);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime endsAt,  Duration remaining)?  $default,) {final _that = this;
switch (_that) {
case _CookingTimer() when $default != null:
return $default(_that.endsAt,_that.remaining);case _:
  return null;

}
}

}

/// @nodoc


class _CookingTimer extends CookingTimer {
  const _CookingTimer({required this.endsAt, required this.remaining}): super._();
  

@override final  DateTime endsAt;
/// Verbleibende Zeit, auf ganze Sekunden aufgerundet.
@override final  Duration remaining;

/// Create a copy of CookingTimer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CookingTimerCopyWith<_CookingTimer> get copyWith => __$CookingTimerCopyWithImpl<_CookingTimer>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CookingTimer&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.remaining, remaining) || other.remaining == remaining));
}


@override
int get hashCode {
    return Object.hash(runtimeType,endsAt,remaining);
}

@override
String toString() {
    return 'CookingTimer(endsAt: $endsAt, remaining: $remaining)';
}


}

/// @nodoc
abstract mixin class _$CookingTimerCopyWith<$Res> implements $CookingTimerCopyWith<$Res> {
  factory _$CookingTimerCopyWith(_CookingTimer value, $Res Function(_CookingTimer) _then) = __$CookingTimerCopyWithImpl;
@override @useResult
$Res call({
 DateTime endsAt, Duration remaining
});




}
/// @nodoc
class __$CookingTimerCopyWithImpl<$Res>
    implements _$CookingTimerCopyWith<$Res> {
  __$CookingTimerCopyWithImpl(this._self, this._then);

  final _CookingTimer _self;
  final $Res Function(_CookingTimer) _then;

/// Create a copy of CookingTimer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? endsAt = null,Object? remaining = null,}) {
  return _then(_CookingTimer(
endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as Duration,
  ));
}


}

// dart format on
