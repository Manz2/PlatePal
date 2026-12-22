// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recipe_actions.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RecipeActionsState {

/// Zuletzt gelöschtes Rezept, solange „Rückgängig“ möglich ist. Die Liste
/// zeigt das Angebot an dessen alter Stelle.
 Recipe? get deleted;/// Der Server hat die letzte Änderung abgelehnt.
 Failure? get failure;
/// Create a copy of RecipeActionsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecipeActionsStateCopyWith<RecipeActionsState> get copyWith => _$RecipeActionsStateCopyWithImpl<RecipeActionsState>(this as RecipeActionsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RecipeActionsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecipeActionsState&&(identical(other.deleted, _this.deleted) || other.deleted == _this.deleted)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as RecipeActionsState;
  return Object.hash(runtimeType,_this.deleted,_this.failure);
}

@override
String toString() {
  final _this = this as RecipeActionsState;
  return 'RecipeActionsState(deleted: ${_this.deleted}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $RecipeActionsStateCopyWith<$Res>  {
  factory $RecipeActionsStateCopyWith(RecipeActionsState value, $Res Function(RecipeActionsState) _then) = _$RecipeActionsStateCopyWithImpl;
@useResult
$Res call({
 Recipe? deleted, Failure? failure
});


$RecipeCopyWith<$Res>? get deleted;$FailureCopyWith<$Res>? get failure;

}
/// @nodoc
class _$RecipeActionsStateCopyWithImpl<$Res>
    implements $RecipeActionsStateCopyWith<$Res> {
  _$RecipeActionsStateCopyWithImpl(this._self, this._then);

  final RecipeActionsState _self;
  final $Res Function(RecipeActionsState) _then;

/// Create a copy of RecipeActionsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? deleted = freezed,Object? failure = freezed,}) {
  return _then(RecipeActionsState(
deleted: freezed == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as Recipe?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}
/// Create a copy of RecipeActionsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecipeCopyWith<$Res>? get deleted {
    if (_self.deleted == null) {
    return null;
  }

  return $RecipeCopyWith<$Res>(_self.deleted!, (value) {
    return _then(_self.copyWith(deleted: value));
  });
}/// Create a copy of RecipeActionsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res>? get failure {
    if (_self.failure == null) {
    return null;
  }

  return $FailureCopyWith<$Res>(_self.failure!, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}


/// Adds pattern-matching-related methods to [RecipeActionsState].
extension RecipeActionsStatePatterns on RecipeActionsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecipeActionsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecipeActionsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecipeActionsState value)  $default,){
final _that = this;
switch (_that) {
case _RecipeActionsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecipeActionsState value)?  $default,){
final _that = this;
switch (_that) {
case _RecipeActionsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Recipe? deleted,  Failure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecipeActionsState() when $default != null:
return $default(_that.deleted,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Recipe? deleted,  Failure? failure)  $default,) {final _that = this;
switch (_that) {
case _RecipeActionsState():
return $default(_that.deleted,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Recipe? deleted,  Failure? failure)?  $default,) {final _that = this;
switch (_that) {
case _RecipeActionsState() when $default != null:
return $default(_that.deleted,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _RecipeActionsState implements RecipeActionsState {
  const _RecipeActionsState({this.deleted, this.failure});
  

/// Zuletzt gelöschtes Rezept, solange „Rückgängig“ möglich ist. Die Liste
/// zeigt das Angebot an dessen alter Stelle.
@override final  Recipe? deleted;
/// Der Server hat die letzte Änderung abgelehnt.
@override final  Failure? failure;

/// Create a copy of RecipeActionsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecipeActionsStateCopyWith<_RecipeActionsState> get copyWith => __$RecipeActionsStateCopyWithImpl<_RecipeActionsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecipeActionsState&&(identical(other.deleted, deleted) || other.deleted == deleted)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,deleted,failure);
}

@override
String toString() {
    return 'RecipeActionsState(deleted: $deleted, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$RecipeActionsStateCopyWith<$Res> implements $RecipeActionsStateCopyWith<$Res> {
  factory _$RecipeActionsStateCopyWith(_RecipeActionsState value, $Res Function(_RecipeActionsState) _then) = __$RecipeActionsStateCopyWithImpl;
@override @useResult
$Res call({
 Recipe? deleted, Failure? failure
});


@override $RecipeCopyWith<$Res>? get deleted;@override $FailureCopyWith<$Res>? get failure;

}
/// @nodoc
class __$RecipeActionsStateCopyWithImpl<$Res>
    implements _$RecipeActionsStateCopyWith<$Res> {
  __$RecipeActionsStateCopyWithImpl(this._self, this._then);

  final _RecipeActionsState _self;
  final $Res Function(_RecipeActionsState) _then;

/// Create a copy of RecipeActionsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? deleted = freezed,Object? failure = freezed,}) {
  return _then(_RecipeActionsState(
deleted: freezed == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as Recipe?,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure?,
  ));
}

/// Create a copy of RecipeActionsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecipeCopyWith<$Res>? get deleted {
    if (_self.deleted == null) {
    return null;
  }

  return $RecipeCopyWith<$Res>(_self.deleted!, (value) {
    return _then(_self.copyWith(deleted: value));
  });
}/// Create a copy of RecipeActionsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res>? get failure {
    if (_self.failure == null) {
    return null;
  }

  return $FailureCopyWith<$Res>(_self.failure!, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}

// dart format on
