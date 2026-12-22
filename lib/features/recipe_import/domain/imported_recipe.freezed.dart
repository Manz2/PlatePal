// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'imported_recipe.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ImportSource {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ImportSource);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ImportSource()';
}


}

/// @nodoc
class $ImportSourceCopyWith<$Res>  {
$ImportSourceCopyWith(ImportSource _, $Res Function(ImportSource) __);
}


/// Adds pattern-matching-related methods to [ImportSource].
extension ImportSourcePatterns on ImportSource {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PhotoSource value)?  photos,TResult Function( LinkSource value)?  link,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PhotoSource() when photos != null:
return photos(_that);case LinkSource() when link != null:
return link(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PhotoSource value)  photos,required TResult Function( LinkSource value)  link,}){
final _that = this;
switch (_that) {
case PhotoSource():
return photos(_that);case LinkSource():
return link(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PhotoSource value)?  photos,TResult? Function( LinkSource value)?  link,}){
final _that = this;
switch (_that) {
case PhotoSource() when photos != null:
return photos(_that);case LinkSource() when link != null:
return link(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( List<String> localPaths)?  photos,TResult Function( Uri url)?  link,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PhotoSource() when photos != null:
return photos(_that.localPaths);case LinkSource() when link != null:
return link(_that.url);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( List<String> localPaths)  photos,required TResult Function( Uri url)  link,}) {final _that = this;
switch (_that) {
case PhotoSource():
return photos(_that.localPaths);case LinkSource():
return link(_that.url);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( List<String> localPaths)?  photos,TResult? Function( Uri url)?  link,}) {final _that = this;
switch (_that) {
case PhotoSource() when photos != null:
return photos(_that.localPaths);case LinkSource() when link != null:
return link(_that.url);case _:
  return null;

}
}

}

/// @nodoc


class PhotoSource implements ImportSource {
  const PhotoSource( List<String> localPaths): _localPaths = localPaths;
  

 final  List<String> _localPaths;
 List<String> get localPaths {
  if (_localPaths is EqualUnmodifiableListView) return _localPaths;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_localPaths);
}


/// Create a copy of ImportSource
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PhotoSourceCopyWith<PhotoSource> get copyWith => _$PhotoSourceCopyWithImpl<PhotoSource>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotoSource&&const DeepCollectionEquality().equals(other.localPaths, _localPaths));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_localPaths));
}

@override
String toString() {
    return 'ImportSource.photos(localPaths: $localPaths)';
}


}

/// @nodoc
abstract mixin class $PhotoSourceCopyWith<$Res> implements $ImportSourceCopyWith<$Res> {
  factory $PhotoSourceCopyWith(PhotoSource value, $Res Function(PhotoSource) _then) = _$PhotoSourceCopyWithImpl;
@useResult
$Res call({
 List<String> localPaths
});




}
/// @nodoc
class _$PhotoSourceCopyWithImpl<$Res>
    implements $PhotoSourceCopyWith<$Res> {
  _$PhotoSourceCopyWithImpl(this._self, this._then);

  final PhotoSource _self;
  final $Res Function(PhotoSource) _then;

/// Create a copy of ImportSource
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? localPaths = null,}) {
  return _then(PhotoSource(
null == localPaths ? _self._localPaths : localPaths // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

/// @nodoc


class LinkSource implements ImportSource {
  const LinkSource(this.url);
  

 final  Uri url;

/// Create a copy of ImportSource
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LinkSourceCopyWith<LinkSource> get copyWith => _$LinkSourceCopyWithImpl<LinkSource>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LinkSource&&(identical(other.url, url) || other.url == url));
}


@override
int get hashCode {
    return Object.hash(runtimeType,url);
}

@override
String toString() {
    return 'ImportSource.link(url: $url)';
}


}

/// @nodoc
abstract mixin class $LinkSourceCopyWith<$Res> implements $ImportSourceCopyWith<$Res> {
  factory $LinkSourceCopyWith(LinkSource value, $Res Function(LinkSource) _then) = _$LinkSourceCopyWithImpl;
@useResult
$Res call({
 Uri url
});




}
/// @nodoc
class _$LinkSourceCopyWithImpl<$Res>
    implements $LinkSourceCopyWith<$Res> {
  _$LinkSourceCopyWithImpl(this._self, this._then);

  final LinkSource _self;
  final $Res Function(LinkSource) _then;

/// Create a copy of ImportSource
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? url = null,}) {
  return _then(LinkSource(
null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as Uri,
  ));
}


}

/// @nodoc
mixin _$ImportedIngredient {

 Ingredient get ingredient;/// Die KI konnte die Stelle nicht sicher lesen.
 bool get uncertain;
/// Create a copy of ImportedIngredient
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImportedIngredientCopyWith<ImportedIngredient> get copyWith => _$ImportedIngredientCopyWithImpl<ImportedIngredient>(this as ImportedIngredient, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ImportedIngredient;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImportedIngredient&&(identical(other.ingredient, _this.ingredient) || other.ingredient == _this.ingredient)&&(identical(other.uncertain, _this.uncertain) || other.uncertain == _this.uncertain));
}


@override
int get hashCode {
  final _this = this as ImportedIngredient;
  return Object.hash(runtimeType,_this.ingredient,_this.uncertain);
}

@override
String toString() {
  final _this = this as ImportedIngredient;
  return 'ImportedIngredient(ingredient: ${_this.ingredient}, uncertain: ${_this.uncertain})';
}


}

/// @nodoc
abstract mixin class $ImportedIngredientCopyWith<$Res>  {
  factory $ImportedIngredientCopyWith(ImportedIngredient value, $Res Function(ImportedIngredient) _then) = _$ImportedIngredientCopyWithImpl;
@useResult
$Res call({
 Ingredient ingredient, bool uncertain
});


$IngredientCopyWith<$Res> get ingredient;

}
/// @nodoc
class _$ImportedIngredientCopyWithImpl<$Res>
    implements $ImportedIngredientCopyWith<$Res> {
  _$ImportedIngredientCopyWithImpl(this._self, this._then);

  final ImportedIngredient _self;
  final $Res Function(ImportedIngredient) _then;

/// Create a copy of ImportedIngredient
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ingredient = null,Object? uncertain = null,}) {
  return _then(ImportedIngredient(
ingredient: null == ingredient ? _self.ingredient : ingredient // ignore: cast_nullable_to_non_nullable
as Ingredient,uncertain: null == uncertain ? _self.uncertain : uncertain // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of ImportedIngredient
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$IngredientCopyWith<$Res> get ingredient {
  
  return $IngredientCopyWith<$Res>(_self.ingredient, (value) {
    return _then(_self.copyWith(ingredient: value));
  });
}
}


/// Adds pattern-matching-related methods to [ImportedIngredient].
extension ImportedIngredientPatterns on ImportedIngredient {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ImportedIngredient value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ImportedIngredient() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ImportedIngredient value)  $default,){
final _that = this;
switch (_that) {
case _ImportedIngredient():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ImportedIngredient value)?  $default,){
final _that = this;
switch (_that) {
case _ImportedIngredient() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Ingredient ingredient,  bool uncertain)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ImportedIngredient() when $default != null:
return $default(_that.ingredient,_that.uncertain);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Ingredient ingredient,  bool uncertain)  $default,) {final _that = this;
switch (_that) {
case _ImportedIngredient():
return $default(_that.ingredient,_that.uncertain);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Ingredient ingredient,  bool uncertain)?  $default,) {final _that = this;
switch (_that) {
case _ImportedIngredient() when $default != null:
return $default(_that.ingredient,_that.uncertain);case _:
  return null;

}
}

}

/// @nodoc


class _ImportedIngredient implements ImportedIngredient {
  const _ImportedIngredient({required this.ingredient, this.uncertain = false});
  

@override final  Ingredient ingredient;
/// Die KI konnte die Stelle nicht sicher lesen.
@override@JsonKey() final  bool uncertain;

/// Create a copy of ImportedIngredient
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ImportedIngredientCopyWith<_ImportedIngredient> get copyWith => __$ImportedIngredientCopyWithImpl<_ImportedIngredient>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImportedIngredient&&(identical(other.ingredient, ingredient) || other.ingredient == ingredient)&&(identical(other.uncertain, uncertain) || other.uncertain == uncertain));
}


@override
int get hashCode {
    return Object.hash(runtimeType,ingredient,uncertain);
}

@override
String toString() {
    return 'ImportedIngredient(ingredient: $ingredient, uncertain: $uncertain)';
}


}

/// @nodoc
abstract mixin class _$ImportedIngredientCopyWith<$Res> implements $ImportedIngredientCopyWith<$Res> {
  factory _$ImportedIngredientCopyWith(_ImportedIngredient value, $Res Function(_ImportedIngredient) _then) = __$ImportedIngredientCopyWithImpl;
@override @useResult
$Res call({
 Ingredient ingredient, bool uncertain
});


@override $IngredientCopyWith<$Res> get ingredient;

}
/// @nodoc
class __$ImportedIngredientCopyWithImpl<$Res>
    implements _$ImportedIngredientCopyWith<$Res> {
  __$ImportedIngredientCopyWithImpl(this._self, this._then);

  final _ImportedIngredient _self;
  final $Res Function(_ImportedIngredient) _then;

/// Create a copy of ImportedIngredient
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ingredient = null,Object? uncertain = null,}) {
  return _then(_ImportedIngredient(
ingredient: null == ingredient ? _self.ingredient : ingredient // ignore: cast_nullable_to_non_nullable
as Ingredient,uncertain: null == uncertain ? _self.uncertain : uncertain // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of ImportedIngredient
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$IngredientCopyWith<$Res> get ingredient {
  
  return $IngredientCopyWith<$Res>(_self.ingredient, (value) {
    return _then(_self.copyWith(ingredient: value));
  });
}
}

/// @nodoc
mixin _$ImportedStep {

 String get text; bool get uncertain;
/// Create a copy of ImportedStep
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImportedStepCopyWith<ImportedStep> get copyWith => _$ImportedStepCopyWithImpl<ImportedStep>(this as ImportedStep, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ImportedStep;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImportedStep&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.uncertain, _this.uncertain) || other.uncertain == _this.uncertain));
}


@override
int get hashCode {
  final _this = this as ImportedStep;
  return Object.hash(runtimeType,_this.text,_this.uncertain);
}

@override
String toString() {
  final _this = this as ImportedStep;
  return 'ImportedStep(text: ${_this.text}, uncertain: ${_this.uncertain})';
}


}

/// @nodoc
abstract mixin class $ImportedStepCopyWith<$Res>  {
  factory $ImportedStepCopyWith(ImportedStep value, $Res Function(ImportedStep) _then) = _$ImportedStepCopyWithImpl;
@useResult
$Res call({
 String text, bool uncertain
});




}
/// @nodoc
class _$ImportedStepCopyWithImpl<$Res>
    implements $ImportedStepCopyWith<$Res> {
  _$ImportedStepCopyWithImpl(this._self, this._then);

  final ImportedStep _self;
  final $Res Function(ImportedStep) _then;

/// Create a copy of ImportedStep
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? text = null,Object? uncertain = null,}) {
  return _then(ImportedStep(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,uncertain: null == uncertain ? _self.uncertain : uncertain // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ImportedStep].
extension ImportedStepPatterns on ImportedStep {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ImportedStep value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ImportedStep() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ImportedStep value)  $default,){
final _that = this;
switch (_that) {
case _ImportedStep():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ImportedStep value)?  $default,){
final _that = this;
switch (_that) {
case _ImportedStep() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String text,  bool uncertain)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ImportedStep() when $default != null:
return $default(_that.text,_that.uncertain);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String text,  bool uncertain)  $default,) {final _that = this;
switch (_that) {
case _ImportedStep():
return $default(_that.text,_that.uncertain);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String text,  bool uncertain)?  $default,) {final _that = this;
switch (_that) {
case _ImportedStep() when $default != null:
return $default(_that.text,_that.uncertain);case _:
  return null;

}
}

}

/// @nodoc


class _ImportedStep implements ImportedStep {
  const _ImportedStep({required this.text, this.uncertain = false});
  

@override final  String text;
@override@JsonKey() final  bool uncertain;

/// Create a copy of ImportedStep
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ImportedStepCopyWith<_ImportedStep> get copyWith => __$ImportedStepCopyWithImpl<_ImportedStep>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImportedStep&&(identical(other.text, text) || other.text == text)&&(identical(other.uncertain, uncertain) || other.uncertain == uncertain));
}


@override
int get hashCode {
    return Object.hash(runtimeType,text,uncertain);
}

@override
String toString() {
    return 'ImportedStep(text: $text, uncertain: $uncertain)';
}


}

/// @nodoc
abstract mixin class _$ImportedStepCopyWith<$Res> implements $ImportedStepCopyWith<$Res> {
  factory _$ImportedStepCopyWith(_ImportedStep value, $Res Function(_ImportedStep) _then) = __$ImportedStepCopyWithImpl;
@override @useResult
$Res call({
 String text, bool uncertain
});




}
/// @nodoc
class __$ImportedStepCopyWithImpl<$Res>
    implements _$ImportedStepCopyWith<$Res> {
  __$ImportedStepCopyWithImpl(this._self, this._then);

  final _ImportedStep _self;
  final $Res Function(_ImportedStep) _then;

/// Create a copy of ImportedStep
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? text = null,Object? uncertain = null,}) {
  return _then(_ImportedStep(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,uncertain: null == uncertain ? _self.uncertain : uncertain // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$ImportedRecipe {

 String get title; String get description; int? get servings; int? get totalMinutes; List<ImportedIngredient> get ingredients; List<ImportedStep> get steps; Set<Diet> get diets; String? get sourceUrl;
/// Create a copy of ImportedRecipe
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImportedRecipeCopyWith<ImportedRecipe> get copyWith => _$ImportedRecipeCopyWithImpl<ImportedRecipe>(this as ImportedRecipe, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ImportedRecipe;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImportedRecipe&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.servings, _this.servings) || other.servings == _this.servings)&&(identical(other.totalMinutes, _this.totalMinutes) || other.totalMinutes == _this.totalMinutes)&&const DeepCollectionEquality().equals(other.ingredients, _this.ingredients)&&const DeepCollectionEquality().equals(other.steps, _this.steps)&&const DeepCollectionEquality().equals(other.diets, _this.diets)&&(identical(other.sourceUrl, _this.sourceUrl) || other.sourceUrl == _this.sourceUrl));
}


@override
int get hashCode {
  final _this = this as ImportedRecipe;
  return Object.hash(runtimeType,_this.title,_this.description,_this.servings,_this.totalMinutes,const DeepCollectionEquality().hash(_this.ingredients),const DeepCollectionEquality().hash(_this.steps),const DeepCollectionEquality().hash(_this.diets),_this.sourceUrl);
}

@override
String toString() {
  final _this = this as ImportedRecipe;
  return 'ImportedRecipe(title: ${_this.title}, description: ${_this.description}, servings: ${_this.servings}, totalMinutes: ${_this.totalMinutes}, ingredients: ${_this.ingredients}, steps: ${_this.steps}, diets: ${_this.diets}, sourceUrl: ${_this.sourceUrl})';
}


}

/// @nodoc
abstract mixin class $ImportedRecipeCopyWith<$Res>  {
  factory $ImportedRecipeCopyWith(ImportedRecipe value, $Res Function(ImportedRecipe) _then) = _$ImportedRecipeCopyWithImpl;
@useResult
$Res call({
 String title, String description, int? servings, int? totalMinutes, List<ImportedIngredient> ingredients, List<ImportedStep> steps, Set<Diet> diets, String? sourceUrl
});




}
/// @nodoc
class _$ImportedRecipeCopyWithImpl<$Res>
    implements $ImportedRecipeCopyWith<$Res> {
  _$ImportedRecipeCopyWithImpl(this._self, this._then);

  final ImportedRecipe _self;
  final $Res Function(ImportedRecipe) _then;

/// Create a copy of ImportedRecipe
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? description = null,Object? servings = freezed,Object? totalMinutes = freezed,Object? ingredients = null,Object? steps = null,Object? diets = null,Object? sourceUrl = freezed,}) {
  return _then(ImportedRecipe(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,servings: freezed == servings ? _self.servings : servings // ignore: cast_nullable_to_non_nullable
as int?,totalMinutes: freezed == totalMinutes ? _self.totalMinutes : totalMinutes // ignore: cast_nullable_to_non_nullable
as int?,ingredients: null == ingredients ? _self.ingredients : ingredients // ignore: cast_nullable_to_non_nullable
as List<ImportedIngredient>,steps: null == steps ? _self.steps : steps // ignore: cast_nullable_to_non_nullable
as List<ImportedStep>,diets: null == diets ? _self.diets : diets // ignore: cast_nullable_to_non_nullable
as Set<Diet>,sourceUrl: freezed == sourceUrl ? _self.sourceUrl : sourceUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ImportedRecipe].
extension ImportedRecipePatterns on ImportedRecipe {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ImportedRecipe value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ImportedRecipe() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ImportedRecipe value)  $default,){
final _that = this;
switch (_that) {
case _ImportedRecipe():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ImportedRecipe value)?  $default,){
final _that = this;
switch (_that) {
case _ImportedRecipe() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  String description,  int? servings,  int? totalMinutes,  List<ImportedIngredient> ingredients,  List<ImportedStep> steps,  Set<Diet> diets,  String? sourceUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ImportedRecipe() when $default != null:
return $default(_that.title,_that.description,_that.servings,_that.totalMinutes,_that.ingredients,_that.steps,_that.diets,_that.sourceUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  String description,  int? servings,  int? totalMinutes,  List<ImportedIngredient> ingredients,  List<ImportedStep> steps,  Set<Diet> diets,  String? sourceUrl)  $default,) {final _that = this;
switch (_that) {
case _ImportedRecipe():
return $default(_that.title,_that.description,_that.servings,_that.totalMinutes,_that.ingredients,_that.steps,_that.diets,_that.sourceUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  String description,  int? servings,  int? totalMinutes,  List<ImportedIngredient> ingredients,  List<ImportedStep> steps,  Set<Diet> diets,  String? sourceUrl)?  $default,) {final _that = this;
switch (_that) {
case _ImportedRecipe() when $default != null:
return $default(_that.title,_that.description,_that.servings,_that.totalMinutes,_that.ingredients,_that.steps,_that.diets,_that.sourceUrl);case _:
  return null;

}
}

}

/// @nodoc


class _ImportedRecipe implements ImportedRecipe {
  const _ImportedRecipe({required this.title, this.description = '', this.servings, this.totalMinutes,  List<ImportedIngredient> ingredients = const <ImportedIngredient>[],  List<ImportedStep> steps = const <ImportedStep>[],  Set<Diet> diets = const <Diet>{}, this.sourceUrl}): _ingredients = ingredients,_steps = steps,_diets = diets;
  

@override final  String title;
@override@JsonKey() final  String description;
@override final  int? servings;
@override final  int? totalMinutes;
 final  List<ImportedIngredient> _ingredients;
@override@JsonKey() List<ImportedIngredient> get ingredients {
  if (_ingredients is EqualUnmodifiableListView) return _ingredients;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_ingredients);
}

 final  List<ImportedStep> _steps;
@override@JsonKey() List<ImportedStep> get steps {
  if (_steps is EqualUnmodifiableListView) return _steps;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_steps);
}

 final  Set<Diet> _diets;
@override@JsonKey() Set<Diet> get diets {
  if (_diets is EqualUnmodifiableSetView) return _diets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_diets);
}

@override final  String? sourceUrl;

/// Create a copy of ImportedRecipe
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ImportedRecipeCopyWith<_ImportedRecipe> get copyWith => __$ImportedRecipeCopyWithImpl<_ImportedRecipe>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImportedRecipe&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.servings, servings) || other.servings == servings)&&(identical(other.totalMinutes, totalMinutes) || other.totalMinutes == totalMinutes)&&const DeepCollectionEquality().equals(other.ingredients, _ingredients)&&const DeepCollectionEquality().equals(other.steps, _steps)&&const DeepCollectionEquality().equals(other.diets, _diets)&&(identical(other.sourceUrl, sourceUrl) || other.sourceUrl == sourceUrl));
}


@override
int get hashCode {
    return Object.hash(runtimeType,title,description,servings,totalMinutes,const DeepCollectionEquality().hash(_ingredients),const DeepCollectionEquality().hash(_steps),const DeepCollectionEquality().hash(_diets),sourceUrl);
}

@override
String toString() {
    return 'ImportedRecipe(title: $title, description: $description, servings: $servings, totalMinutes: $totalMinutes, ingredients: $ingredients, steps: $steps, diets: $diets, sourceUrl: $sourceUrl)';
}


}

/// @nodoc
abstract mixin class _$ImportedRecipeCopyWith<$Res> implements $ImportedRecipeCopyWith<$Res> {
  factory _$ImportedRecipeCopyWith(_ImportedRecipe value, $Res Function(_ImportedRecipe) _then) = __$ImportedRecipeCopyWithImpl;
@override @useResult
$Res call({
 String title, String description, int? servings, int? totalMinutes, List<ImportedIngredient> ingredients, List<ImportedStep> steps, Set<Diet> diets, String? sourceUrl
});




}
/// @nodoc
class __$ImportedRecipeCopyWithImpl<$Res>
    implements _$ImportedRecipeCopyWith<$Res> {
  __$ImportedRecipeCopyWithImpl(this._self, this._then);

  final _ImportedRecipe _self;
  final $Res Function(_ImportedRecipe) _then;

/// Create a copy of ImportedRecipe
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? description = null,Object? servings = freezed,Object? totalMinutes = freezed,Object? ingredients = null,Object? steps = null,Object? diets = null,Object? sourceUrl = freezed,}) {
  return _then(_ImportedRecipe(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,servings: freezed == servings ? _self.servings : servings // ignore: cast_nullable_to_non_nullable
as int?,totalMinutes: freezed == totalMinutes ? _self.totalMinutes : totalMinutes // ignore: cast_nullable_to_non_nullable
as int?,ingredients: null == ingredients ? _self._ingredients : ingredients // ignore: cast_nullable_to_non_nullable
as List<ImportedIngredient>,steps: null == steps ? _self._steps : steps // ignore: cast_nullable_to_non_nullable
as List<ImportedStep>,diets: null == diets ? _self._diets : diets // ignore: cast_nullable_to_non_nullable
as Set<Diet>,sourceUrl: freezed == sourceUrl ? _self.sourceUrl : sourceUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
