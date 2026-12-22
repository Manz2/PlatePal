// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recipe_draft.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$IngredientDraft {

 int get key; String get name; String get amount;/// Zutat, aus der die Zeile entstand. Solange der Mengentext gleich bleibt,
/// gelten ihre erkannte Menge und Einheit weiter.
 Ingredient? get source;/// Die KI konnte die Stelle nicht sicher lesen.
 bool get uncertain;
/// Create a copy of IngredientDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IngredientDraftCopyWith<IngredientDraft> get copyWith => _$IngredientDraftCopyWithImpl<IngredientDraft>(this as IngredientDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as IngredientDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is IngredientDraft&&(identical(other.key, _this.key) || other.key == _this.key)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.uncertain, _this.uncertain) || other.uncertain == _this.uncertain));
}


@override
int get hashCode {
  final _this = this as IngredientDraft;
  return Object.hash(runtimeType,_this.key,_this.name,_this.amount,_this.source,_this.uncertain);
}

@override
String toString() {
  final _this = this as IngredientDraft;
  return 'IngredientDraft(key: ${_this.key}, name: ${_this.name}, amount: ${_this.amount}, source: ${_this.source}, uncertain: ${_this.uncertain})';
}


}

/// @nodoc
abstract mixin class $IngredientDraftCopyWith<$Res>  {
  factory $IngredientDraftCopyWith(IngredientDraft value, $Res Function(IngredientDraft) _then) = _$IngredientDraftCopyWithImpl;
@useResult
$Res call({
 int key, String name, String amount, Ingredient? source, bool uncertain
});


$IngredientCopyWith<$Res>? get source;

}
/// @nodoc
class _$IngredientDraftCopyWithImpl<$Res>
    implements $IngredientDraftCopyWith<$Res> {
  _$IngredientDraftCopyWithImpl(this._self, this._then);

  final IngredientDraft _self;
  final $Res Function(IngredientDraft) _then;

/// Create a copy of IngredientDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = null,Object? name = null,Object? amount = null,Object? source = freezed,Object? uncertain = null,}) {
  return _then(IngredientDraft(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as String,source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as Ingredient?,uncertain: null == uncertain ? _self.uncertain : uncertain // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of IngredientDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$IngredientCopyWith<$Res>? get source {
    if (_self.source == null) {
    return null;
  }

  return $IngredientCopyWith<$Res>(_self.source!, (value) {
    return _then(_self.copyWith(source: value));
  });
}
}


/// Adds pattern-matching-related methods to [IngredientDraft].
extension IngredientDraftPatterns on IngredientDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _IngredientDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _IngredientDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _IngredientDraft value)  $default,){
final _that = this;
switch (_that) {
case _IngredientDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _IngredientDraft value)?  $default,){
final _that = this;
switch (_that) {
case _IngredientDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int key,  String name,  String amount,  Ingredient? source,  bool uncertain)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _IngredientDraft() when $default != null:
return $default(_that.key,_that.name,_that.amount,_that.source,_that.uncertain);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int key,  String name,  String amount,  Ingredient? source,  bool uncertain)  $default,) {final _that = this;
switch (_that) {
case _IngredientDraft():
return $default(_that.key,_that.name,_that.amount,_that.source,_that.uncertain);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int key,  String name,  String amount,  Ingredient? source,  bool uncertain)?  $default,) {final _that = this;
switch (_that) {
case _IngredientDraft() when $default != null:
return $default(_that.key,_that.name,_that.amount,_that.source,_that.uncertain);case _:
  return null;

}
}

}

/// @nodoc


class _IngredientDraft extends IngredientDraft {
  const _IngredientDraft({required this.key, this.name = '', this.amount = '', this.source, this.uncertain = false}): super._();
  

@override final  int key;
@override@JsonKey() final  String name;
@override@JsonKey() final  String amount;
/// Zutat, aus der die Zeile entstand. Solange der Mengentext gleich bleibt,
/// gelten ihre erkannte Menge und Einheit weiter.
@override final  Ingredient? source;
/// Die KI konnte die Stelle nicht sicher lesen.
@override@JsonKey() final  bool uncertain;

/// Create a copy of IngredientDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$IngredientDraftCopyWith<_IngredientDraft> get copyWith => __$IngredientDraftCopyWithImpl<_IngredientDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _IngredientDraft&&(identical(other.key, key) || other.key == key)&&(identical(other.name, name) || other.name == name)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.source, source) || other.source == source)&&(identical(other.uncertain, uncertain) || other.uncertain == uncertain));
}


@override
int get hashCode {
    return Object.hash(runtimeType,key,name,amount,source,uncertain);
}

@override
String toString() {
    return 'IngredientDraft(key: $key, name: $name, amount: $amount, source: $source, uncertain: $uncertain)';
}


}

/// @nodoc
abstract mixin class _$IngredientDraftCopyWith<$Res> implements $IngredientDraftCopyWith<$Res> {
  factory _$IngredientDraftCopyWith(_IngredientDraft value, $Res Function(_IngredientDraft) _then) = __$IngredientDraftCopyWithImpl;
@override @useResult
$Res call({
 int key, String name, String amount, Ingredient? source, bool uncertain
});


@override $IngredientCopyWith<$Res>? get source;

}
/// @nodoc
class __$IngredientDraftCopyWithImpl<$Res>
    implements _$IngredientDraftCopyWith<$Res> {
  __$IngredientDraftCopyWithImpl(this._self, this._then);

  final _IngredientDraft _self;
  final $Res Function(_IngredientDraft) _then;

/// Create a copy of IngredientDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = null,Object? name = null,Object? amount = null,Object? source = freezed,Object? uncertain = null,}) {
  return _then(_IngredientDraft(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as String,source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as Ingredient?,uncertain: null == uncertain ? _self.uncertain : uncertain // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of IngredientDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$IngredientCopyWith<$Res>? get source {
    if (_self.source == null) {
    return null;
  }

  return $IngredientCopyWith<$Res>(_self.source!, (value) {
    return _then(_self.copyWith(source: value));
  });
}
}

/// @nodoc
mixin _$StepDraft {

 int get key; String get text; bool get uncertain;
/// Create a copy of StepDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StepDraftCopyWith<StepDraft> get copyWith => _$StepDraftCopyWithImpl<StepDraft>(this as StepDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StepDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StepDraft&&(identical(other.key, _this.key) || other.key == _this.key)&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.uncertain, _this.uncertain) || other.uncertain == _this.uncertain));
}


@override
int get hashCode {
  final _this = this as StepDraft;
  return Object.hash(runtimeType,_this.key,_this.text,_this.uncertain);
}

@override
String toString() {
  final _this = this as StepDraft;
  return 'StepDraft(key: ${_this.key}, text: ${_this.text}, uncertain: ${_this.uncertain})';
}


}

/// @nodoc
abstract mixin class $StepDraftCopyWith<$Res>  {
  factory $StepDraftCopyWith(StepDraft value, $Res Function(StepDraft) _then) = _$StepDraftCopyWithImpl;
@useResult
$Res call({
 int key, String text, bool uncertain
});




}
/// @nodoc
class _$StepDraftCopyWithImpl<$Res>
    implements $StepDraftCopyWith<$Res> {
  _$StepDraftCopyWithImpl(this._self, this._then);

  final StepDraft _self;
  final $Res Function(StepDraft) _then;

/// Create a copy of StepDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = null,Object? text = null,Object? uncertain = null,}) {
  return _then(StepDraft(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as int,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,uncertain: null == uncertain ? _self.uncertain : uncertain // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [StepDraft].
extension StepDraftPatterns on StepDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StepDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StepDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StepDraft value)  $default,){
final _that = this;
switch (_that) {
case _StepDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StepDraft value)?  $default,){
final _that = this;
switch (_that) {
case _StepDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int key,  String text,  bool uncertain)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StepDraft() when $default != null:
return $default(_that.key,_that.text,_that.uncertain);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int key,  String text,  bool uncertain)  $default,) {final _that = this;
switch (_that) {
case _StepDraft():
return $default(_that.key,_that.text,_that.uncertain);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int key,  String text,  bool uncertain)?  $default,) {final _that = this;
switch (_that) {
case _StepDraft() when $default != null:
return $default(_that.key,_that.text,_that.uncertain);case _:
  return null;

}
}

}

/// @nodoc


class _StepDraft extends StepDraft {
  const _StepDraft({required this.key, this.text = '', this.uncertain = false}): super._();
  

@override final  int key;
@override@JsonKey() final  String text;
@override@JsonKey() final  bool uncertain;

/// Create a copy of StepDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StepDraftCopyWith<_StepDraft> get copyWith => __$StepDraftCopyWithImpl<_StepDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StepDraft&&(identical(other.key, key) || other.key == key)&&(identical(other.text, text) || other.text == text)&&(identical(other.uncertain, uncertain) || other.uncertain == uncertain));
}


@override
int get hashCode {
    return Object.hash(runtimeType,key,text,uncertain);
}

@override
String toString() {
    return 'StepDraft(key: $key, text: $text, uncertain: $uncertain)';
}


}

/// @nodoc
abstract mixin class _$StepDraftCopyWith<$Res> implements $StepDraftCopyWith<$Res> {
  factory _$StepDraftCopyWith(_StepDraft value, $Res Function(_StepDraft) _then) = __$StepDraftCopyWithImpl;
@override @useResult
$Res call({
 int key, String text, bool uncertain
});




}
/// @nodoc
class __$StepDraftCopyWithImpl<$Res>
    implements _$StepDraftCopyWith<$Res> {
  __$StepDraftCopyWithImpl(this._self, this._then);

  final _StepDraft _self;
  final $Res Function(_StepDraft) _then;

/// Create a copy of StepDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = null,Object? text = null,Object? uncertain = null,}) {
  return _then(_StepDraft(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as int,text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,uncertain: null == uncertain ? _self.uncertain : uncertain // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$RecipeDraft {

 String get title; String get description; int? get servings; int? get totalMinutes; List<IngredientDraft> get ingredients; List<StepDraft> get steps; Set<Diet> get diets; StoredImage? get cover; List<StoredImage> get attachments; String get sourceUrl;/// Schlüssel der nächsten neuen Zeile.
 int get nextKey;
/// Create a copy of RecipeDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecipeDraftCopyWith<RecipeDraft> get copyWith => _$RecipeDraftCopyWithImpl<RecipeDraft>(this as RecipeDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RecipeDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecipeDraft&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.servings, _this.servings) || other.servings == _this.servings)&&(identical(other.totalMinutes, _this.totalMinutes) || other.totalMinutes == _this.totalMinutes)&&const DeepCollectionEquality().equals(other.ingredients, _this.ingredients)&&const DeepCollectionEquality().equals(other.steps, _this.steps)&&const DeepCollectionEquality().equals(other.diets, _this.diets)&&(identical(other.cover, _this.cover) || other.cover == _this.cover)&&const DeepCollectionEquality().equals(other.attachments, _this.attachments)&&(identical(other.sourceUrl, _this.sourceUrl) || other.sourceUrl == _this.sourceUrl)&&(identical(other.nextKey, _this.nextKey) || other.nextKey == _this.nextKey));
}


@override
int get hashCode {
  final _this = this as RecipeDraft;
  return Object.hash(runtimeType,_this.title,_this.description,_this.servings,_this.totalMinutes,const DeepCollectionEquality().hash(_this.ingredients),const DeepCollectionEquality().hash(_this.steps),const DeepCollectionEquality().hash(_this.diets),_this.cover,const DeepCollectionEquality().hash(_this.attachments),_this.sourceUrl,_this.nextKey);
}

@override
String toString() {
  final _this = this as RecipeDraft;
  return 'RecipeDraft(title: ${_this.title}, description: ${_this.description}, servings: ${_this.servings}, totalMinutes: ${_this.totalMinutes}, ingredients: ${_this.ingredients}, steps: ${_this.steps}, diets: ${_this.diets}, cover: ${_this.cover}, attachments: ${_this.attachments}, sourceUrl: ${_this.sourceUrl}, nextKey: ${_this.nextKey})';
}


}

/// @nodoc
abstract mixin class $RecipeDraftCopyWith<$Res>  {
  factory $RecipeDraftCopyWith(RecipeDraft value, $Res Function(RecipeDraft) _then) = _$RecipeDraftCopyWithImpl;
@useResult
$Res call({
 String title, String description, int? servings, int? totalMinutes, List<IngredientDraft> ingredients, List<StepDraft> steps, Set<Diet> diets, StoredImage? cover, List<StoredImage> attachments, String sourceUrl, int nextKey
});


$StoredImageCopyWith<$Res>? get cover;

}
/// @nodoc
class _$RecipeDraftCopyWithImpl<$Res>
    implements $RecipeDraftCopyWith<$Res> {
  _$RecipeDraftCopyWithImpl(this._self, this._then);

  final RecipeDraft _self;
  final $Res Function(RecipeDraft) _then;

/// Create a copy of RecipeDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? description = null,Object? servings = freezed,Object? totalMinutes = freezed,Object? ingredients = null,Object? steps = null,Object? diets = null,Object? cover = freezed,Object? attachments = null,Object? sourceUrl = null,Object? nextKey = null,}) {
  return _then(RecipeDraft(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,servings: freezed == servings ? _self.servings : servings // ignore: cast_nullable_to_non_nullable
as int?,totalMinutes: freezed == totalMinutes ? _self.totalMinutes : totalMinutes // ignore: cast_nullable_to_non_nullable
as int?,ingredients: null == ingredients ? _self.ingredients : ingredients // ignore: cast_nullable_to_non_nullable
as List<IngredientDraft>,steps: null == steps ? _self.steps : steps // ignore: cast_nullable_to_non_nullable
as List<StepDraft>,diets: null == diets ? _self.diets : diets // ignore: cast_nullable_to_non_nullable
as Set<Diet>,cover: freezed == cover ? _self.cover : cover // ignore: cast_nullable_to_non_nullable
as StoredImage?,attachments: null == attachments ? _self.attachments : attachments // ignore: cast_nullable_to_non_nullable
as List<StoredImage>,sourceUrl: null == sourceUrl ? _self.sourceUrl : sourceUrl // ignore: cast_nullable_to_non_nullable
as String,nextKey: null == nextKey ? _self.nextKey : nextKey // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of RecipeDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StoredImageCopyWith<$Res>? get cover {
    if (_self.cover == null) {
    return null;
  }

  return $StoredImageCopyWith<$Res>(_self.cover!, (value) {
    return _then(_self.copyWith(cover: value));
  });
}
}


/// Adds pattern-matching-related methods to [RecipeDraft].
extension RecipeDraftPatterns on RecipeDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecipeDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecipeDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecipeDraft value)  $default,){
final _that = this;
switch (_that) {
case _RecipeDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecipeDraft value)?  $default,){
final _that = this;
switch (_that) {
case _RecipeDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  String description,  int? servings,  int? totalMinutes,  List<IngredientDraft> ingredients,  List<StepDraft> steps,  Set<Diet> diets,  StoredImage? cover,  List<StoredImage> attachments,  String sourceUrl,  int nextKey)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecipeDraft() when $default != null:
return $default(_that.title,_that.description,_that.servings,_that.totalMinutes,_that.ingredients,_that.steps,_that.diets,_that.cover,_that.attachments,_that.sourceUrl,_that.nextKey);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  String description,  int? servings,  int? totalMinutes,  List<IngredientDraft> ingredients,  List<StepDraft> steps,  Set<Diet> diets,  StoredImage? cover,  List<StoredImage> attachments,  String sourceUrl,  int nextKey)  $default,) {final _that = this;
switch (_that) {
case _RecipeDraft():
return $default(_that.title,_that.description,_that.servings,_that.totalMinutes,_that.ingredients,_that.steps,_that.diets,_that.cover,_that.attachments,_that.sourceUrl,_that.nextKey);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  String description,  int? servings,  int? totalMinutes,  List<IngredientDraft> ingredients,  List<StepDraft> steps,  Set<Diet> diets,  StoredImage? cover,  List<StoredImage> attachments,  String sourceUrl,  int nextKey)?  $default,) {final _that = this;
switch (_that) {
case _RecipeDraft() when $default != null:
return $default(_that.title,_that.description,_that.servings,_that.totalMinutes,_that.ingredients,_that.steps,_that.diets,_that.cover,_that.attachments,_that.sourceUrl,_that.nextKey);case _:
  return null;

}
}

}

/// @nodoc


class _RecipeDraft extends RecipeDraft {
  const _RecipeDraft({this.title = '', this.description = '', this.servings, this.totalMinutes,  List<IngredientDraft> ingredients = const <IngredientDraft>[],  List<StepDraft> steps = const <StepDraft>[],  Set<Diet> diets = const <Diet>{}, this.cover,  List<StoredImage> attachments = const <StoredImage>[], this.sourceUrl = '', this.nextKey = 0}): _ingredients = ingredients,_steps = steps,_diets = diets,_attachments = attachments,super._();
  

@override@JsonKey() final  String title;
@override@JsonKey() final  String description;
@override final  int? servings;
@override final  int? totalMinutes;
 final  List<IngredientDraft> _ingredients;
@override@JsonKey() List<IngredientDraft> get ingredients {
  if (_ingredients is EqualUnmodifiableListView) return _ingredients;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_ingredients);
}

 final  List<StepDraft> _steps;
@override@JsonKey() List<StepDraft> get steps {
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

@override final  StoredImage? cover;
 final  List<StoredImage> _attachments;
@override@JsonKey() List<StoredImage> get attachments {
  if (_attachments is EqualUnmodifiableListView) return _attachments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_attachments);
}

@override@JsonKey() final  String sourceUrl;
/// Schlüssel der nächsten neuen Zeile.
@override@JsonKey() final  int nextKey;

/// Create a copy of RecipeDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecipeDraftCopyWith<_RecipeDraft> get copyWith => __$RecipeDraftCopyWithImpl<_RecipeDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecipeDraft&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.servings, servings) || other.servings == servings)&&(identical(other.totalMinutes, totalMinutes) || other.totalMinutes == totalMinutes)&&const DeepCollectionEquality().equals(other.ingredients, _ingredients)&&const DeepCollectionEquality().equals(other.steps, _steps)&&const DeepCollectionEquality().equals(other.diets, _diets)&&(identical(other.cover, cover) || other.cover == cover)&&const DeepCollectionEquality().equals(other.attachments, _attachments)&&(identical(other.sourceUrl, sourceUrl) || other.sourceUrl == sourceUrl)&&(identical(other.nextKey, nextKey) || other.nextKey == nextKey));
}


@override
int get hashCode {
    return Object.hash(runtimeType,title,description,servings,totalMinutes,const DeepCollectionEquality().hash(_ingredients),const DeepCollectionEquality().hash(_steps),const DeepCollectionEquality().hash(_diets),cover,const DeepCollectionEquality().hash(_attachments),sourceUrl,nextKey);
}

@override
String toString() {
    return 'RecipeDraft(title: $title, description: $description, servings: $servings, totalMinutes: $totalMinutes, ingredients: $ingredients, steps: $steps, diets: $diets, cover: $cover, attachments: $attachments, sourceUrl: $sourceUrl, nextKey: $nextKey)';
}


}

/// @nodoc
abstract mixin class _$RecipeDraftCopyWith<$Res> implements $RecipeDraftCopyWith<$Res> {
  factory _$RecipeDraftCopyWith(_RecipeDraft value, $Res Function(_RecipeDraft) _then) = __$RecipeDraftCopyWithImpl;
@override @useResult
$Res call({
 String title, String description, int? servings, int? totalMinutes, List<IngredientDraft> ingredients, List<StepDraft> steps, Set<Diet> diets, StoredImage? cover, List<StoredImage> attachments, String sourceUrl, int nextKey
});


@override $StoredImageCopyWith<$Res>? get cover;

}
/// @nodoc
class __$RecipeDraftCopyWithImpl<$Res>
    implements _$RecipeDraftCopyWith<$Res> {
  __$RecipeDraftCopyWithImpl(this._self, this._then);

  final _RecipeDraft _self;
  final $Res Function(_RecipeDraft) _then;

/// Create a copy of RecipeDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? description = null,Object? servings = freezed,Object? totalMinutes = freezed,Object? ingredients = null,Object? steps = null,Object? diets = null,Object? cover = freezed,Object? attachments = null,Object? sourceUrl = null,Object? nextKey = null,}) {
  return _then(_RecipeDraft(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,servings: freezed == servings ? _self.servings : servings // ignore: cast_nullable_to_non_nullable
as int?,totalMinutes: freezed == totalMinutes ? _self.totalMinutes : totalMinutes // ignore: cast_nullable_to_non_nullable
as int?,ingredients: null == ingredients ? _self._ingredients : ingredients // ignore: cast_nullable_to_non_nullable
as List<IngredientDraft>,steps: null == steps ? _self._steps : steps // ignore: cast_nullable_to_non_nullable
as List<StepDraft>,diets: null == diets ? _self._diets : diets // ignore: cast_nullable_to_non_nullable
as Set<Diet>,cover: freezed == cover ? _self.cover : cover // ignore: cast_nullable_to_non_nullable
as StoredImage?,attachments: null == attachments ? _self._attachments : attachments // ignore: cast_nullable_to_non_nullable
as List<StoredImage>,sourceUrl: null == sourceUrl ? _self.sourceUrl : sourceUrl // ignore: cast_nullable_to_non_nullable
as String,nextKey: null == nextKey ? _self.nextKey : nextKey // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of RecipeDraft
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StoredImageCopyWith<$Res>? get cover {
    if (_self.cover == null) {
    return null;
  }

  return $StoredImageCopyWith<$Res>(_self.cover!, (value) {
    return _then(_self.copyWith(cover: value));
  });
}
}

// dart format on
