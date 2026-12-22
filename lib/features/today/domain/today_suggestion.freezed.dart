// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'today_suggestion.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TodaySuggestion {

 DateTime get day; List<String> get shown;
/// Create a copy of TodaySuggestion
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TodaySuggestionCopyWith<TodaySuggestion> get copyWith => _$TodaySuggestionCopyWithImpl<TodaySuggestion>(this as TodaySuggestion, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TodaySuggestion;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TodaySuggestion&&(identical(other.day, _this.day) || other.day == _this.day)&&const DeepCollectionEquality().equals(other.shown, _this.shown));
}


@override
int get hashCode {
  final _this = this as TodaySuggestion;
  return Object.hash(runtimeType,_this.day,const DeepCollectionEquality().hash(_this.shown));
}

@override
String toString() {
  final _this = this as TodaySuggestion;
  return 'TodaySuggestion(day: ${_this.day}, shown: ${_this.shown})';
}


}

/// @nodoc
abstract mixin class $TodaySuggestionCopyWith<$Res>  {
  factory $TodaySuggestionCopyWith(TodaySuggestion value, $Res Function(TodaySuggestion) _then) = _$TodaySuggestionCopyWithImpl;
@useResult
$Res call({
 DateTime day, List<String> shown
});




}
/// @nodoc
class _$TodaySuggestionCopyWithImpl<$Res>
    implements $TodaySuggestionCopyWith<$Res> {
  _$TodaySuggestionCopyWithImpl(this._self, this._then);

  final TodaySuggestion _self;
  final $Res Function(TodaySuggestion) _then;

/// Create a copy of TodaySuggestion
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? day = null,Object? shown = null,}) {
  return _then(TodaySuggestion(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as DateTime,shown: null == shown ? _self.shown : shown // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [TodaySuggestion].
extension TodaySuggestionPatterns on TodaySuggestion {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TodaySuggestion value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TodaySuggestion() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TodaySuggestion value)  $default,){
final _that = this;
switch (_that) {
case _TodaySuggestion():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TodaySuggestion value)?  $default,){
final _that = this;
switch (_that) {
case _TodaySuggestion() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime day,  List<String> shown)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TodaySuggestion() when $default != null:
return $default(_that.day,_that.shown);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime day,  List<String> shown)  $default,) {final _that = this;
switch (_that) {
case _TodaySuggestion():
return $default(_that.day,_that.shown);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime day,  List<String> shown)?  $default,) {final _that = this;
switch (_that) {
case _TodaySuggestion() when $default != null:
return $default(_that.day,_that.shown);case _:
  return null;

}
}

}

/// @nodoc


class _TodaySuggestion extends TodaySuggestion {
  const _TodaySuggestion({required this.day, required  List<String> shown}): _shown = shown,super._();
  

@override final  DateTime day;
 final  List<String> _shown;
@override List<String> get shown {
  if (_shown is EqualUnmodifiableListView) return _shown;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_shown);
}


/// Create a copy of TodaySuggestion
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TodaySuggestionCopyWith<_TodaySuggestion> get copyWith => __$TodaySuggestionCopyWithImpl<_TodaySuggestion>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TodaySuggestion&&(identical(other.day, day) || other.day == day)&&const DeepCollectionEquality().equals(other.shown, _shown));
}


@override
int get hashCode {
    return Object.hash(runtimeType,day,const DeepCollectionEquality().hash(_shown));
}

@override
String toString() {
    return 'TodaySuggestion(day: $day, shown: $shown)';
}


}

/// @nodoc
abstract mixin class _$TodaySuggestionCopyWith<$Res> implements $TodaySuggestionCopyWith<$Res> {
  factory _$TodaySuggestionCopyWith(_TodaySuggestion value, $Res Function(_TodaySuggestion) _then) = __$TodaySuggestionCopyWithImpl;
@override @useResult
$Res call({
 DateTime day, List<String> shown
});




}
/// @nodoc
class __$TodaySuggestionCopyWithImpl<$Res>
    implements _$TodaySuggestionCopyWith<$Res> {
  __$TodaySuggestionCopyWithImpl(this._self, this._then);

  final _TodaySuggestion _self;
  final $Res Function(_TodaySuggestion) _then;

/// Create a copy of TodaySuggestion
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? day = null,Object? shown = null,}) {
  return _then(_TodaySuggestion(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as DateTime,shown: null == shown ? _self._shown : shown // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
