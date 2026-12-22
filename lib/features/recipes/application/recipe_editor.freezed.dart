// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recipe_editor.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RecipeEditorState {

/// ID des Rezepts; bei einem neuen schon beim Öffnen vergeben.
 String get id; RecipeDraft get draft;/// Stand beim Öffnen. Nur Abweichungen davon werden gespeichert.
 RecipeDraft get initial;/// Rezept beim Öffnen, `null` bei einem neuen.
 Recipe? get before;/// Der Entwurf stammt aus dem KI-Import und will geprüft werden.
 bool get isReview;/// Nach dem ersten Versuch zu speichern stehen Fehler an den Feldern.
 bool get showIssues;/// Hier wird gerade ein Bild übernommen.
 PhotoSlot? get addingTo;/// Hier ging das letzte Bild schief, und warum.
 ({Failure failure, PhotoSlot slot,})? get photoError;
/// Create a copy of RecipeEditorState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecipeEditorStateCopyWith<RecipeEditorState> get copyWith => _$RecipeEditorStateCopyWithImpl<RecipeEditorState>(this as RecipeEditorState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RecipeEditorState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecipeEditorState&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.draft, _this.draft) || other.draft == _this.draft)&&(identical(other.initial, _this.initial) || other.initial == _this.initial)&&(identical(other.before, _this.before) || other.before == _this.before)&&(identical(other.isReview, _this.isReview) || other.isReview == _this.isReview)&&(identical(other.showIssues, _this.showIssues) || other.showIssues == _this.showIssues)&&(identical(other.addingTo, _this.addingTo) || other.addingTo == _this.addingTo)&&(identical(other.photoError, _this.photoError) || other.photoError == _this.photoError));
}


@override
int get hashCode {
  final _this = this as RecipeEditorState;
  return Object.hash(runtimeType,_this.id,_this.draft,_this.initial,_this.before,_this.isReview,_this.showIssues,_this.addingTo,_this.photoError);
}

@override
String toString() {
  final _this = this as RecipeEditorState;
  return 'RecipeEditorState(id: ${_this.id}, draft: ${_this.draft}, initial: ${_this.initial}, before: ${_this.before}, isReview: ${_this.isReview}, showIssues: ${_this.showIssues}, addingTo: ${_this.addingTo}, photoError: ${_this.photoError})';
}


}

/// @nodoc
abstract mixin class $RecipeEditorStateCopyWith<$Res>  {
  factory $RecipeEditorStateCopyWith(RecipeEditorState value, $Res Function(RecipeEditorState) _then) = _$RecipeEditorStateCopyWithImpl;
@useResult
$Res call({
 String id, RecipeDraft draft, RecipeDraft initial, Recipe? before, bool isReview, bool showIssues, PhotoSlot? addingTo, ({Failure failure, PhotoSlot slot,})? photoError
});


$RecipeDraftCopyWith<$Res> get draft;$RecipeDraftCopyWith<$Res> get initial;$RecipeCopyWith<$Res>? get before;

}
/// @nodoc
class _$RecipeEditorStateCopyWithImpl<$Res>
    implements $RecipeEditorStateCopyWith<$Res> {
  _$RecipeEditorStateCopyWithImpl(this._self, this._then);

  final RecipeEditorState _self;
  final $Res Function(RecipeEditorState) _then;

/// Create a copy of RecipeEditorState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? draft = null,Object? initial = null,Object? before = freezed,Object? isReview = null,Object? showIssues = null,Object? addingTo = freezed,Object? photoError = freezed,}) {
  return _then(RecipeEditorState(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as RecipeDraft,initial: null == initial ? _self.initial : initial // ignore: cast_nullable_to_non_nullable
as RecipeDraft,before: freezed == before ? _self.before : before // ignore: cast_nullable_to_non_nullable
as Recipe?,isReview: null == isReview ? _self.isReview : isReview // ignore: cast_nullable_to_non_nullable
as bool,showIssues: null == showIssues ? _self.showIssues : showIssues // ignore: cast_nullable_to_non_nullable
as bool,addingTo: freezed == addingTo ? _self.addingTo : addingTo // ignore: cast_nullable_to_non_nullable
as PhotoSlot?,photoError: freezed == photoError ? _self.photoError : photoError // ignore: cast_nullable_to_non_nullable
as ({Failure failure, PhotoSlot slot,})?,
  ));
}
/// Create a copy of RecipeEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecipeDraftCopyWith<$Res> get draft {
  
  return $RecipeDraftCopyWith<$Res>(_self.draft, (value) {
    return _then(_self.copyWith(draft: value));
  });
}/// Create a copy of RecipeEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecipeDraftCopyWith<$Res> get initial {
  
  return $RecipeDraftCopyWith<$Res>(_self.initial, (value) {
    return _then(_self.copyWith(initial: value));
  });
}/// Create a copy of RecipeEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecipeCopyWith<$Res>? get before {
    if (_self.before == null) {
    return null;
  }

  return $RecipeCopyWith<$Res>(_self.before!, (value) {
    return _then(_self.copyWith(before: value));
  });
}
}


/// Adds pattern-matching-related methods to [RecipeEditorState].
extension RecipeEditorStatePatterns on RecipeEditorState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecipeEditorState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecipeEditorState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecipeEditorState value)  $default,){
final _that = this;
switch (_that) {
case _RecipeEditorState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecipeEditorState value)?  $default,){
final _that = this;
switch (_that) {
case _RecipeEditorState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  RecipeDraft draft,  RecipeDraft initial,  Recipe? before,  bool isReview,  bool showIssues,  PhotoSlot? addingTo,  ({Failure failure, PhotoSlot slot,})? photoError)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecipeEditorState() when $default != null:
return $default(_that.id,_that.draft,_that.initial,_that.before,_that.isReview,_that.showIssues,_that.addingTo,_that.photoError);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  RecipeDraft draft,  RecipeDraft initial,  Recipe? before,  bool isReview,  bool showIssues,  PhotoSlot? addingTo,  ({Failure failure, PhotoSlot slot,})? photoError)  $default,) {final _that = this;
switch (_that) {
case _RecipeEditorState():
return $default(_that.id,_that.draft,_that.initial,_that.before,_that.isReview,_that.showIssues,_that.addingTo,_that.photoError);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  RecipeDraft draft,  RecipeDraft initial,  Recipe? before,  bool isReview,  bool showIssues,  PhotoSlot? addingTo,  ({Failure failure, PhotoSlot slot,})? photoError)?  $default,) {final _that = this;
switch (_that) {
case _RecipeEditorState() when $default != null:
return $default(_that.id,_that.draft,_that.initial,_that.before,_that.isReview,_that.showIssues,_that.addingTo,_that.photoError);case _:
  return null;

}
}

}

/// @nodoc


class _RecipeEditorState extends RecipeEditorState {
  const _RecipeEditorState({required this.id, required this.draft, required this.initial, this.before, this.isReview = false, this.showIssues = false, this.addingTo, this.photoError}): super._();
  

/// ID des Rezepts; bei einem neuen schon beim Öffnen vergeben.
@override final  String id;
@override final  RecipeDraft draft;
/// Stand beim Öffnen. Nur Abweichungen davon werden gespeichert.
@override final  RecipeDraft initial;
/// Rezept beim Öffnen, `null` bei einem neuen.
@override final  Recipe? before;
/// Der Entwurf stammt aus dem KI-Import und will geprüft werden.
@override@JsonKey() final  bool isReview;
/// Nach dem ersten Versuch zu speichern stehen Fehler an den Feldern.
@override@JsonKey() final  bool showIssues;
/// Hier wird gerade ein Bild übernommen.
@override final  PhotoSlot? addingTo;
/// Hier ging das letzte Bild schief, und warum.
@override final  ({Failure failure, PhotoSlot slot,})? photoError;

/// Create a copy of RecipeEditorState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecipeEditorStateCopyWith<_RecipeEditorState> get copyWith => __$RecipeEditorStateCopyWithImpl<_RecipeEditorState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecipeEditorState&&(identical(other.id, id) || other.id == id)&&(identical(other.draft, draft) || other.draft == draft)&&(identical(other.initial, initial) || other.initial == initial)&&(identical(other.before, before) || other.before == before)&&(identical(other.isReview, isReview) || other.isReview == isReview)&&(identical(other.showIssues, showIssues) || other.showIssues == showIssues)&&(identical(other.addingTo, addingTo) || other.addingTo == addingTo)&&(identical(other.photoError, photoError) || other.photoError == photoError));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,draft,initial,before,isReview,showIssues,addingTo,photoError);
}

@override
String toString() {
    return 'RecipeEditorState(id: $id, draft: $draft, initial: $initial, before: $before, isReview: $isReview, showIssues: $showIssues, addingTo: $addingTo, photoError: $photoError)';
}


}

/// @nodoc
abstract mixin class _$RecipeEditorStateCopyWith<$Res> implements $RecipeEditorStateCopyWith<$Res> {
  factory _$RecipeEditorStateCopyWith(_RecipeEditorState value, $Res Function(_RecipeEditorState) _then) = __$RecipeEditorStateCopyWithImpl;
@override @useResult
$Res call({
 String id, RecipeDraft draft, RecipeDraft initial, Recipe? before, bool isReview, bool showIssues, PhotoSlot? addingTo, ({Failure failure, PhotoSlot slot,})? photoError
});


@override $RecipeDraftCopyWith<$Res> get draft;@override $RecipeDraftCopyWith<$Res> get initial;@override $RecipeCopyWith<$Res>? get before;

}
/// @nodoc
class __$RecipeEditorStateCopyWithImpl<$Res>
    implements _$RecipeEditorStateCopyWith<$Res> {
  __$RecipeEditorStateCopyWithImpl(this._self, this._then);

  final _RecipeEditorState _self;
  final $Res Function(_RecipeEditorState) _then;

/// Create a copy of RecipeEditorState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? draft = null,Object? initial = null,Object? before = freezed,Object? isReview = null,Object? showIssues = null,Object? addingTo = freezed,Object? photoError = freezed,}) {
  return _then(_RecipeEditorState(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as RecipeDraft,initial: null == initial ? _self.initial : initial // ignore: cast_nullable_to_non_nullable
as RecipeDraft,before: freezed == before ? _self.before : before // ignore: cast_nullable_to_non_nullable
as Recipe?,isReview: null == isReview ? _self.isReview : isReview // ignore: cast_nullable_to_non_nullable
as bool,showIssues: null == showIssues ? _self.showIssues : showIssues // ignore: cast_nullable_to_non_nullable
as bool,addingTo: freezed == addingTo ? _self.addingTo : addingTo // ignore: cast_nullable_to_non_nullable
as PhotoSlot?,photoError: freezed == photoError ? _self.photoError : photoError // ignore: cast_nullable_to_non_nullable
as ({Failure failure, PhotoSlot slot,})?,
  ));
}

/// Create a copy of RecipeEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecipeDraftCopyWith<$Res> get draft {
  
  return $RecipeDraftCopyWith<$Res>(_self.draft, (value) {
    return _then(_self.copyWith(draft: value));
  });
}/// Create a copy of RecipeEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecipeDraftCopyWith<$Res> get initial {
  
  return $RecipeDraftCopyWith<$Res>(_self.initial, (value) {
    return _then(_self.copyWith(initial: value));
  });
}/// Create a copy of RecipeEditorState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RecipeCopyWith<$Res>? get before {
    if (_self.before == null) {
    return null;
  }

  return $RecipeCopyWith<$Res>(_self.before!, (value) {
    return _then(_self.copyWith(before: value));
  });
}
}

// dart format on
