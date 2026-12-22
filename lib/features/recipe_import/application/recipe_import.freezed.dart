// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recipe_import.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RecipeImportState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RecipeImportState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RecipeImportState()';
}


}

/// @nodoc
class $RecipeImportStateCopyWith<$Res>  {
$RecipeImportStateCopyWith(RecipeImportState _, $Res Function(RecipeImportState) __);
}


/// Adds pattern-matching-related methods to [RecipeImportState].
extension RecipeImportStatePatterns on RecipeImportState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ImportIdle value)?  idle,TResult Function( ImportRunning value)?  running,TResult Function( ImportFailed value)?  failed,TResult Function( ImportDone value)?  done,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ImportIdle() when idle != null:
return idle(_that);case ImportRunning() when running != null:
return running(_that);case ImportFailed() when failed != null:
return failed(_that);case ImportDone() when done != null:
return done(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ImportIdle value)  idle,required TResult Function( ImportRunning value)  running,required TResult Function( ImportFailed value)  failed,required TResult Function( ImportDone value)  done,}){
final _that = this;
switch (_that) {
case ImportIdle():
return idle(_that);case ImportRunning():
return running(_that);case ImportFailed():
return failed(_that);case ImportDone():
return done(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ImportIdle value)?  idle,TResult? Function( ImportRunning value)?  running,TResult? Function( ImportFailed value)?  failed,TResult? Function( ImportDone value)?  done,}){
final _that = this;
switch (_that) {
case ImportIdle() when idle != null:
return idle(_that);case ImportRunning() when running != null:
return running(_that);case ImportFailed() when failed != null:
return failed(_that);case ImportDone() when done != null:
return done(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  idle,TResult Function( ImportSource source)?  running,TResult Function( ImportSource source,  Failure failure)?  failed,TResult Function( ImportSource source)?  done,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ImportIdle() when idle != null:
return idle();case ImportRunning() when running != null:
return running(_that.source);case ImportFailed() when failed != null:
return failed(_that.source,_that.failure);case ImportDone() when done != null:
return done(_that.source);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  idle,required TResult Function( ImportSource source)  running,required TResult Function( ImportSource source,  Failure failure)  failed,required TResult Function( ImportSource source)  done,}) {final _that = this;
switch (_that) {
case ImportIdle():
return idle();case ImportRunning():
return running(_that.source);case ImportFailed():
return failed(_that.source,_that.failure);case ImportDone():
return done(_that.source);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  idle,TResult? Function( ImportSource source)?  running,TResult? Function( ImportSource source,  Failure failure)?  failed,TResult? Function( ImportSource source)?  done,}) {final _that = this;
switch (_that) {
case ImportIdle() when idle != null:
return idle();case ImportRunning() when running != null:
return running(_that.source);case ImportFailed() when failed != null:
return failed(_that.source,_that.failure);case ImportDone() when done != null:
return done(_that.source);case _:
  return null;

}
}

}

/// @nodoc


class ImportIdle implements RecipeImportState {
  const ImportIdle();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ImportIdle);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RecipeImportState.idle()';
}


}




/// @nodoc


class ImportRunning implements RecipeImportState {
  const ImportRunning(this.source);
  

 final  ImportSource source;

/// Create a copy of RecipeImportState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImportRunningCopyWith<ImportRunning> get copyWith => _$ImportRunningCopyWithImpl<ImportRunning>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ImportRunning&&(identical(other.source, source) || other.source == source));
}


@override
int get hashCode {
    return Object.hash(runtimeType,source);
}

@override
String toString() {
    return 'RecipeImportState.running(source: $source)';
}


}

/// @nodoc
abstract mixin class $ImportRunningCopyWith<$Res> implements $RecipeImportStateCopyWith<$Res> {
  factory $ImportRunningCopyWith(ImportRunning value, $Res Function(ImportRunning) _then) = _$ImportRunningCopyWithImpl;
@useResult
$Res call({
 ImportSource source
});


$ImportSourceCopyWith<$Res> get source;

}
/// @nodoc
class _$ImportRunningCopyWithImpl<$Res>
    implements $ImportRunningCopyWith<$Res> {
  _$ImportRunningCopyWithImpl(this._self, this._then);

  final ImportRunning _self;
  final $Res Function(ImportRunning) _then;

/// Create a copy of RecipeImportState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? source = null,}) {
  return _then(ImportRunning(
null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as ImportSource,
  ));
}

/// Create a copy of RecipeImportState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImportSourceCopyWith<$Res> get source {
  
  return $ImportSourceCopyWith<$Res>(_self.source, (value) {
    return _then(_self.copyWith(source: value));
  });
}
}

/// @nodoc


class ImportFailed implements RecipeImportState {
  const ImportFailed(this.source, this.failure);
  

 final  ImportSource source;
 final  Failure failure;

/// Create a copy of RecipeImportState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImportFailedCopyWith<ImportFailed> get copyWith => _$ImportFailedCopyWithImpl<ImportFailed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ImportFailed&&(identical(other.source, source) || other.source == source)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,source,failure);
}

@override
String toString() {
    return 'RecipeImportState.failed(source: $source, failure: $failure)';
}


}

/// @nodoc
abstract mixin class $ImportFailedCopyWith<$Res> implements $RecipeImportStateCopyWith<$Res> {
  factory $ImportFailedCopyWith(ImportFailed value, $Res Function(ImportFailed) _then) = _$ImportFailedCopyWithImpl;
@useResult
$Res call({
 ImportSource source, Failure failure
});


$ImportSourceCopyWith<$Res> get source;$FailureCopyWith<$Res> get failure;

}
/// @nodoc
class _$ImportFailedCopyWithImpl<$Res>
    implements $ImportFailedCopyWith<$Res> {
  _$ImportFailedCopyWithImpl(this._self, this._then);

  final ImportFailed _self;
  final $Res Function(ImportFailed) _then;

/// Create a copy of RecipeImportState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? source = null,Object? failure = null,}) {
  return _then(ImportFailed(
null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as ImportSource,null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as Failure,
  ));
}

/// Create a copy of RecipeImportState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImportSourceCopyWith<$Res> get source {
  
  return $ImportSourceCopyWith<$Res>(_self.source, (value) {
    return _then(_self.copyWith(source: value));
  });
}/// Create a copy of RecipeImportState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FailureCopyWith<$Res> get failure {
  
  return $FailureCopyWith<$Res>(_self.failure, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}

/// @nodoc


class ImportDone implements RecipeImportState {
  const ImportDone(this.source);
  

 final  ImportSource source;

/// Create a copy of RecipeImportState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImportDoneCopyWith<ImportDone> get copyWith => _$ImportDoneCopyWithImpl<ImportDone>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ImportDone&&(identical(other.source, source) || other.source == source));
}


@override
int get hashCode {
    return Object.hash(runtimeType,source);
}

@override
String toString() {
    return 'RecipeImportState.done(source: $source)';
}


}

/// @nodoc
abstract mixin class $ImportDoneCopyWith<$Res> implements $RecipeImportStateCopyWith<$Res> {
  factory $ImportDoneCopyWith(ImportDone value, $Res Function(ImportDone) _then) = _$ImportDoneCopyWithImpl;
@useResult
$Res call({
 ImportSource source
});


$ImportSourceCopyWith<$Res> get source;

}
/// @nodoc
class _$ImportDoneCopyWithImpl<$Res>
    implements $ImportDoneCopyWith<$Res> {
  _$ImportDoneCopyWithImpl(this._self, this._then);

  final ImportDone _self;
  final $Res Function(ImportDone) _then;

/// Create a copy of RecipeImportState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? source = null,}) {
  return _then(ImportDone(
null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as ImportSource,
  ));
}

/// Create a copy of RecipeImportState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ImportSourceCopyWith<$Res> get source {
  
  return $ImportSourceCopyWith<$Res>(_self.source, (value) {
    return _then(_self.copyWith(source: value));
  });
}
}

// dart format on
