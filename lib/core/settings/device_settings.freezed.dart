// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'device_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DeviceSettings {

 Appearance get appearance; AppLanguage get language; double get recipeFontSize; RecipeSort get recipeSort;
/// Create a copy of DeviceSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeviceSettingsCopyWith<DeviceSettings> get copyWith => _$DeviceSettingsCopyWithImpl<DeviceSettings>(this as DeviceSettings, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DeviceSettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeviceSettings&&(identical(other.appearance, _this.appearance) || other.appearance == _this.appearance)&&(identical(other.language, _this.language) || other.language == _this.language)&&(identical(other.recipeFontSize, _this.recipeFontSize) || other.recipeFontSize == _this.recipeFontSize)&&(identical(other.recipeSort, _this.recipeSort) || other.recipeSort == _this.recipeSort));
}


@override
int get hashCode {
  final _this = this as DeviceSettings;
  return Object.hash(runtimeType,_this.appearance,_this.language,_this.recipeFontSize,_this.recipeSort);
}

@override
String toString() {
  final _this = this as DeviceSettings;
  return 'DeviceSettings(appearance: ${_this.appearance}, language: ${_this.language}, recipeFontSize: ${_this.recipeFontSize}, recipeSort: ${_this.recipeSort})';
}


}

/// @nodoc
abstract mixin class $DeviceSettingsCopyWith<$Res>  {
  factory $DeviceSettingsCopyWith(DeviceSettings value, $Res Function(DeviceSettings) _then) = _$DeviceSettingsCopyWithImpl;
@useResult
$Res call({
 Appearance appearance, AppLanguage language, double recipeFontSize, RecipeSort recipeSort
});




}
/// @nodoc
class _$DeviceSettingsCopyWithImpl<$Res>
    implements $DeviceSettingsCopyWith<$Res> {
  _$DeviceSettingsCopyWithImpl(this._self, this._then);

  final DeviceSettings _self;
  final $Res Function(DeviceSettings) _then;

/// Create a copy of DeviceSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? appearance = null,Object? language = null,Object? recipeFontSize = null,Object? recipeSort = null,}) {
  return _then(DeviceSettings(
appearance: null == appearance ? _self.appearance : appearance // ignore: cast_nullable_to_non_nullable
as Appearance,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as AppLanguage,recipeFontSize: null == recipeFontSize ? _self.recipeFontSize : recipeFontSize // ignore: cast_nullable_to_non_nullable
as double,recipeSort: null == recipeSort ? _self.recipeSort : recipeSort // ignore: cast_nullable_to_non_nullable
as RecipeSort,
  ));
}

}


/// Adds pattern-matching-related methods to [DeviceSettings].
extension DeviceSettingsPatterns on DeviceSettings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeviceSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeviceSettings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeviceSettings value)  $default,){
final _that = this;
switch (_that) {
case _DeviceSettings():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeviceSettings value)?  $default,){
final _that = this;
switch (_that) {
case _DeviceSettings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Appearance appearance,  AppLanguage language,  double recipeFontSize,  RecipeSort recipeSort)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DeviceSettings() when $default != null:
return $default(_that.appearance,_that.language,_that.recipeFontSize,_that.recipeSort);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Appearance appearance,  AppLanguage language,  double recipeFontSize,  RecipeSort recipeSort)  $default,) {final _that = this;
switch (_that) {
case _DeviceSettings():
return $default(_that.appearance,_that.language,_that.recipeFontSize,_that.recipeSort);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Appearance appearance,  AppLanguage language,  double recipeFontSize,  RecipeSort recipeSort)?  $default,) {final _that = this;
switch (_that) {
case _DeviceSettings() when $default != null:
return $default(_that.appearance,_that.language,_that.recipeFontSize,_that.recipeSort);case _:
  return null;

}
}

}

/// @nodoc


class _DeviceSettings extends DeviceSettings {
  const _DeviceSettings({this.appearance = Appearance.system, this.language = AppLanguage.system, this.recipeFontSize = DeviceSettings.defaultFontSize, this.recipeSort = RecipeSort.newest}): super._();
  

@override@JsonKey() final  Appearance appearance;
@override@JsonKey() final  AppLanguage language;
@override@JsonKey() final  double recipeFontSize;
@override@JsonKey() final  RecipeSort recipeSort;

/// Create a copy of DeviceSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeviceSettingsCopyWith<_DeviceSettings> get copyWith => __$DeviceSettingsCopyWithImpl<_DeviceSettings>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeviceSettings&&(identical(other.appearance, appearance) || other.appearance == appearance)&&(identical(other.language, language) || other.language == language)&&(identical(other.recipeFontSize, recipeFontSize) || other.recipeFontSize == recipeFontSize)&&(identical(other.recipeSort, recipeSort) || other.recipeSort == recipeSort));
}


@override
int get hashCode {
    return Object.hash(runtimeType,appearance,language,recipeFontSize,recipeSort);
}

@override
String toString() {
    return 'DeviceSettings(appearance: $appearance, language: $language, recipeFontSize: $recipeFontSize, recipeSort: $recipeSort)';
}


}

/// @nodoc
abstract mixin class _$DeviceSettingsCopyWith<$Res> implements $DeviceSettingsCopyWith<$Res> {
  factory _$DeviceSettingsCopyWith(_DeviceSettings value, $Res Function(_DeviceSettings) _then) = __$DeviceSettingsCopyWithImpl;
@override @useResult
$Res call({
 Appearance appearance, AppLanguage language, double recipeFontSize, RecipeSort recipeSort
});




}
/// @nodoc
class __$DeviceSettingsCopyWithImpl<$Res>
    implements _$DeviceSettingsCopyWith<$Res> {
  __$DeviceSettingsCopyWithImpl(this._self, this._then);

  final _DeviceSettings _self;
  final $Res Function(_DeviceSettings) _then;

/// Create a copy of DeviceSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? appearance = null,Object? language = null,Object? recipeFontSize = null,Object? recipeSort = null,}) {
  return _then(_DeviceSettings(
appearance: null == appearance ? _self.appearance : appearance // ignore: cast_nullable_to_non_nullable
as Appearance,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as AppLanguage,recipeFontSize: null == recipeFontSize ? _self.recipeFontSize : recipeFontSize // ignore: cast_nullable_to_non_nullable
as double,recipeSort: null == recipeSort ? _self.recipeSort : recipeSort // ignore: cast_nullable_to_non_nullable
as RecipeSort,
  ));
}


}

// dart format on
