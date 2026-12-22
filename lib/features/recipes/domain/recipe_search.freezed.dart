// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recipe_search.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RecipeFilter {

 String get query; Set<Diet> get diets;
/// Create a copy of RecipeFilter
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RecipeFilterCopyWith<RecipeFilter> get copyWith => _$RecipeFilterCopyWithImpl<RecipeFilter>(this as RecipeFilter, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RecipeFilter;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RecipeFilter&&(identical(other.query, _this.query) || other.query == _this.query)&&const DeepCollectionEquality().equals(other.diets, _this.diets));
}


@override
int get hashCode {
  final _this = this as RecipeFilter;
  return Object.hash(runtimeType,_this.query,const DeepCollectionEquality().hash(_this.diets));
}

@override
String toString() {
  final _this = this as RecipeFilter;
  return 'RecipeFilter(query: ${_this.query}, diets: ${_this.diets})';
}


}

/// @nodoc
abstract mixin class $RecipeFilterCopyWith<$Res>  {
  factory $RecipeFilterCopyWith(RecipeFilter value, $Res Function(RecipeFilter) _then) = _$RecipeFilterCopyWithImpl;
@useResult
$Res call({
 String query, Set<Diet> diets
});




}
/// @nodoc
class _$RecipeFilterCopyWithImpl<$Res>
    implements $RecipeFilterCopyWith<$Res> {
  _$RecipeFilterCopyWithImpl(this._self, this._then);

  final RecipeFilter _self;
  final $Res Function(RecipeFilter) _then;

/// Create a copy of RecipeFilter
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? query = null,Object? diets = null,}) {
  return _then(RecipeFilter(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,diets: null == diets ? _self.diets : diets // ignore: cast_nullable_to_non_nullable
as Set<Diet>,
  ));
}

}


/// Adds pattern-matching-related methods to [RecipeFilter].
extension RecipeFilterPatterns on RecipeFilter {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RecipeFilter value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RecipeFilter() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RecipeFilter value)  $default,){
final _that = this;
switch (_that) {
case _RecipeFilter():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RecipeFilter value)?  $default,){
final _that = this;
switch (_that) {
case _RecipeFilter() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String query,  Set<Diet> diets)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RecipeFilter() when $default != null:
return $default(_that.query,_that.diets);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String query,  Set<Diet> diets)  $default,) {final _that = this;
switch (_that) {
case _RecipeFilter():
return $default(_that.query,_that.diets);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String query,  Set<Diet> diets)?  $default,) {final _that = this;
switch (_that) {
case _RecipeFilter() when $default != null:
return $default(_that.query,_that.diets);case _:
  return null;

}
}

}

/// @nodoc


class _RecipeFilter implements RecipeFilter {
  const _RecipeFilter({this.query = '',  Set<Diet> diets = const <Diet>{}}): _diets = diets;
  

@override@JsonKey() final  String query;
 final  Set<Diet> _diets;
@override@JsonKey() Set<Diet> get diets {
  if (_diets is EqualUnmodifiableSetView) return _diets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_diets);
}


/// Create a copy of RecipeFilter
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RecipeFilterCopyWith<_RecipeFilter> get copyWith => __$RecipeFilterCopyWithImpl<_RecipeFilter>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RecipeFilter&&(identical(other.query, query) || other.query == query)&&const DeepCollectionEquality().equals(other.diets, _diets));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query,const DeepCollectionEquality().hash(_diets));
}

@override
String toString() {
    return 'RecipeFilter(query: $query, diets: $diets)';
}


}

/// @nodoc
abstract mixin class _$RecipeFilterCopyWith<$Res> implements $RecipeFilterCopyWith<$Res> {
  factory _$RecipeFilterCopyWith(_RecipeFilter value, $Res Function(_RecipeFilter) _then) = __$RecipeFilterCopyWithImpl;
@override @useResult
$Res call({
 String query, Set<Diet> diets
});




}
/// @nodoc
class __$RecipeFilterCopyWithImpl<$Res>
    implements _$RecipeFilterCopyWith<$Res> {
  __$RecipeFilterCopyWithImpl(this._self, this._then);

  final _RecipeFilter _self;
  final $Res Function(_RecipeFilter) _then;

/// Create a copy of RecipeFilter
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? query = null,Object? diets = null,}) {
  return _then(_RecipeFilter(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,diets: null == diets ? _self._diets : diets // ignore: cast_nullable_to_non_nullable
as Set<Diet>,
  ));
}


}

// dart format on
