// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cafe_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CafeModel {

 String get id; String get name; String get address; double get latitude; double get longitude; double get rating;@JsonKey(name: 'review_count') int get reviewCount;@JsonKey(name: 'image_url') String? get imageUrl;@JsonKey(name: 'opening_hours') String? get openingHours;@JsonKey(name: 'price_range') String? get priceRange; List<String> get categories; List<AspectSentimentModel> get absa;
/// Create a copy of CafeModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CafeModelCopyWith<CafeModel> get copyWith => _$CafeModelCopyWithImpl<CafeModel>(this as CafeModel, _$identity);

  /// Serializes this CafeModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CafeModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CafeModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.address, _this.address) || other.address == _this.address)&&(identical(other.latitude, _this.latitude) || other.latitude == _this.latitude)&&(identical(other.longitude, _this.longitude) || other.longitude == _this.longitude)&&(identical(other.rating, _this.rating) || other.rating == _this.rating)&&(identical(other.reviewCount, _this.reviewCount) || other.reviewCount == _this.reviewCount)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.openingHours, _this.openingHours) || other.openingHours == _this.openingHours)&&(identical(other.priceRange, _this.priceRange) || other.priceRange == _this.priceRange)&&const DeepCollectionEquality().equals(other.categories, _this.categories)&&const DeepCollectionEquality().equals(other.absa, _this.absa));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CafeModel;
  return Object.hash(runtimeType,_this.id,_this.name,_this.address,_this.latitude,_this.longitude,_this.rating,_this.reviewCount,_this.imageUrl,_this.openingHours,_this.priceRange,const DeepCollectionEquality().hash(_this.categories),const DeepCollectionEquality().hash(_this.absa));
}

@override
String toString() {
  final _this = this as CafeModel;
  return 'CafeModel(id: ${_this.id}, name: ${_this.name}, address: ${_this.address}, latitude: ${_this.latitude}, longitude: ${_this.longitude}, rating: ${_this.rating}, reviewCount: ${_this.reviewCount}, imageUrl: ${_this.imageUrl}, openingHours: ${_this.openingHours}, priceRange: ${_this.priceRange}, categories: ${_this.categories}, absa: ${_this.absa})';
}


}

/// @nodoc
abstract mixin class $CafeModelCopyWith<$Res>  {
  factory $CafeModelCopyWith(CafeModel value, $Res Function(CafeModel) _then) = _$CafeModelCopyWithImpl;
@useResult
$Res call({
 String id, String name, String address, double latitude, double longitude, double rating,@JsonKey(name: 'review_count') int reviewCount,@JsonKey(name: 'image_url') String? imageUrl,@JsonKey(name: 'opening_hours') String? openingHours,@JsonKey(name: 'price_range') String? priceRange, List<String> categories, List<AspectSentimentModel> absa
});




}
/// @nodoc
class _$CafeModelCopyWithImpl<$Res>
    implements $CafeModelCopyWith<$Res> {
  _$CafeModelCopyWithImpl(this._self, this._then);

  final CafeModel _self;
  final $Res Function(CafeModel) _then;

/// Create a copy of CafeModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? address = null,Object? latitude = null,Object? longitude = null,Object? rating = null,Object? reviewCount = null,Object? imageUrl = freezed,Object? openingHours = freezed,Object? priceRange = freezed,Object? categories = null,Object? absa = null,}) {
  return _then(CafeModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double,reviewCount: null == reviewCount ? _self.reviewCount : reviewCount // ignore: cast_nullable_to_non_nullable
as int,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,openingHours: freezed == openingHours ? _self.openingHours : openingHours // ignore: cast_nullable_to_non_nullable
as String?,priceRange: freezed == priceRange ? _self.priceRange : priceRange // ignore: cast_nullable_to_non_nullable
as String?,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<String>,absa: null == absa ? _self.absa : absa // ignore: cast_nullable_to_non_nullable
as List<AspectSentimentModel>,
  ));
}

}


/// Adds pattern-matching-related methods to [CafeModel].
extension CafeModelPatterns on CafeModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CafeModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CafeModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CafeModel value)  $default,){
final _that = this;
switch (_that) {
case _CafeModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CafeModel value)?  $default,){
final _that = this;
switch (_that) {
case _CafeModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String address,  double latitude,  double longitude,  double rating, @JsonKey(name: 'review_count')  int reviewCount, @JsonKey(name: 'image_url')  String? imageUrl, @JsonKey(name: 'opening_hours')  String? openingHours, @JsonKey(name: 'price_range')  String? priceRange,  List<String> categories,  List<AspectSentimentModel> absa)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CafeModel() when $default != null:
return $default(_that.id,_that.name,_that.address,_that.latitude,_that.longitude,_that.rating,_that.reviewCount,_that.imageUrl,_that.openingHours,_that.priceRange,_that.categories,_that.absa);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String address,  double latitude,  double longitude,  double rating, @JsonKey(name: 'review_count')  int reviewCount, @JsonKey(name: 'image_url')  String? imageUrl, @JsonKey(name: 'opening_hours')  String? openingHours, @JsonKey(name: 'price_range')  String? priceRange,  List<String> categories,  List<AspectSentimentModel> absa)  $default,) {final _that = this;
switch (_that) {
case _CafeModel():
return $default(_that.id,_that.name,_that.address,_that.latitude,_that.longitude,_that.rating,_that.reviewCount,_that.imageUrl,_that.openingHours,_that.priceRange,_that.categories,_that.absa);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String address,  double latitude,  double longitude,  double rating, @JsonKey(name: 'review_count')  int reviewCount, @JsonKey(name: 'image_url')  String? imageUrl, @JsonKey(name: 'opening_hours')  String? openingHours, @JsonKey(name: 'price_range')  String? priceRange,  List<String> categories,  List<AspectSentimentModel> absa)?  $default,) {final _that = this;
switch (_that) {
case _CafeModel() when $default != null:
return $default(_that.id,_that.name,_that.address,_that.latitude,_that.longitude,_that.rating,_that.reviewCount,_that.imageUrl,_that.openingHours,_that.priceRange,_that.categories,_that.absa);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CafeModel implements CafeModel {
  const _CafeModel({required this.id, required this.name, required this.address, required this.latitude, required this.longitude, required this.rating, @JsonKey(name: 'review_count') required this.reviewCount, @JsonKey(name: 'image_url') this.imageUrl, @JsonKey(name: 'opening_hours') this.openingHours, @JsonKey(name: 'price_range') this.priceRange,  List<String> categories = const [],  List<AspectSentimentModel> absa = const []}): _categories = categories,_absa = absa;
  factory _CafeModel.fromJson(Map<String, dynamic> json) => _$CafeModelFromJson(json);

@override final  String id;
@override final  String name;
@override final  String address;
@override final  double latitude;
@override final  double longitude;
@override final  double rating;
@override@JsonKey(name: 'review_count') final  int reviewCount;
@override@JsonKey(name: 'image_url') final  String? imageUrl;
@override@JsonKey(name: 'opening_hours') final  String? openingHours;
@override@JsonKey(name: 'price_range') final  String? priceRange;
 final  List<String> _categories;
@override@JsonKey() List<String> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

 final  List<AspectSentimentModel> _absa;
@override@JsonKey() List<AspectSentimentModel> get absa {
  if (_absa is EqualUnmodifiableListView) return _absa;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_absa);
}


/// Create a copy of CafeModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CafeModelCopyWith<_CafeModel> get copyWith => __$CafeModelCopyWithImpl<_CafeModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CafeModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CafeModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.address, address) || other.address == address)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.rating, rating) || other.rating == rating)&&(identical(other.reviewCount, reviewCount) || other.reviewCount == reviewCount)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.openingHours, openingHours) || other.openingHours == openingHours)&&(identical(other.priceRange, priceRange) || other.priceRange == priceRange)&&const DeepCollectionEquality().equals(other.categories, _categories)&&const DeepCollectionEquality().equals(other.absa, _absa));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,address,latitude,longitude,rating,reviewCount,imageUrl,openingHours,priceRange,const DeepCollectionEquality().hash(_categories),const DeepCollectionEquality().hash(_absa));
}

@override
String toString() {
    return 'CafeModel(id: $id, name: $name, address: $address, latitude: $latitude, longitude: $longitude, rating: $rating, reviewCount: $reviewCount, imageUrl: $imageUrl, openingHours: $openingHours, priceRange: $priceRange, categories: $categories, absa: $absa)';
}


}

/// @nodoc
abstract mixin class _$CafeModelCopyWith<$Res> implements $CafeModelCopyWith<$Res> {
  factory _$CafeModelCopyWith(_CafeModel value, $Res Function(_CafeModel) _then) = __$CafeModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String address, double latitude, double longitude, double rating,@JsonKey(name: 'review_count') int reviewCount,@JsonKey(name: 'image_url') String? imageUrl,@JsonKey(name: 'opening_hours') String? openingHours,@JsonKey(name: 'price_range') String? priceRange, List<String> categories, List<AspectSentimentModel> absa
});




}
/// @nodoc
class __$CafeModelCopyWithImpl<$Res>
    implements _$CafeModelCopyWith<$Res> {
  __$CafeModelCopyWithImpl(this._self, this._then);

  final _CafeModel _self;
  final $Res Function(_CafeModel) _then;

/// Create a copy of CafeModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? address = null,Object? latitude = null,Object? longitude = null,Object? rating = null,Object? reviewCount = null,Object? imageUrl = freezed,Object? openingHours = freezed,Object? priceRange = freezed,Object? categories = null,Object? absa = null,}) {
  return _then(_CafeModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,address: null == address ? _self.address : address // ignore: cast_nullable_to_non_nullable
as String,latitude: null == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double,longitude: null == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double,rating: null == rating ? _self.rating : rating // ignore: cast_nullable_to_non_nullable
as double,reviewCount: null == reviewCount ? _self.reviewCount : reviewCount // ignore: cast_nullable_to_non_nullable
as int,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,openingHours: freezed == openingHours ? _self.openingHours : openingHours // ignore: cast_nullable_to_non_nullable
as String?,priceRange: freezed == priceRange ? _self.priceRange : priceRange // ignore: cast_nullable_to_non_nullable
as String?,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<String>,absa: null == absa ? _self._absa : absa // ignore: cast_nullable_to_non_nullable
as List<AspectSentimentModel>,
  ));
}


}


/// @nodoc
mixin _$AspectSentimentModel {

 String get aspect; String get sentiment; double get confidence;
/// Create a copy of AspectSentimentModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AspectSentimentModelCopyWith<AspectSentimentModel> get copyWith => _$AspectSentimentModelCopyWithImpl<AspectSentimentModel>(this as AspectSentimentModel, _$identity);

  /// Serializes this AspectSentimentModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AspectSentimentModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AspectSentimentModel&&(identical(other.aspect, _this.aspect) || other.aspect == _this.aspect)&&(identical(other.sentiment, _this.sentiment) || other.sentiment == _this.sentiment)&&(identical(other.confidence, _this.confidence) || other.confidence == _this.confidence));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AspectSentimentModel;
  return Object.hash(runtimeType,_this.aspect,_this.sentiment,_this.confidence);
}

@override
String toString() {
  final _this = this as AspectSentimentModel;
  return 'AspectSentimentModel(aspect: ${_this.aspect}, sentiment: ${_this.sentiment}, confidence: ${_this.confidence})';
}


}

/// @nodoc
abstract mixin class $AspectSentimentModelCopyWith<$Res>  {
  factory $AspectSentimentModelCopyWith(AspectSentimentModel value, $Res Function(AspectSentimentModel) _then) = _$AspectSentimentModelCopyWithImpl;
@useResult
$Res call({
 String aspect, String sentiment, double confidence
});




}
/// @nodoc
class _$AspectSentimentModelCopyWithImpl<$Res>
    implements $AspectSentimentModelCopyWith<$Res> {
  _$AspectSentimentModelCopyWithImpl(this._self, this._then);

  final AspectSentimentModel _self;
  final $Res Function(AspectSentimentModel) _then;

/// Create a copy of AspectSentimentModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? aspect = null,Object? sentiment = null,Object? confidence = null,}) {
  return _then(AspectSentimentModel(
aspect: null == aspect ? _self.aspect : aspect // ignore: cast_nullable_to_non_nullable
as String,sentiment: null == sentiment ? _self.sentiment : sentiment // ignore: cast_nullable_to_non_nullable
as String,confidence: null == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [AspectSentimentModel].
extension AspectSentimentModelPatterns on AspectSentimentModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AspectSentimentModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AspectSentimentModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AspectSentimentModel value)  $default,){
final _that = this;
switch (_that) {
case _AspectSentimentModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AspectSentimentModel value)?  $default,){
final _that = this;
switch (_that) {
case _AspectSentimentModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String aspect,  String sentiment,  double confidence)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AspectSentimentModel() when $default != null:
return $default(_that.aspect,_that.sentiment,_that.confidence);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String aspect,  String sentiment,  double confidence)  $default,) {final _that = this;
switch (_that) {
case _AspectSentimentModel():
return $default(_that.aspect,_that.sentiment,_that.confidence);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String aspect,  String sentiment,  double confidence)?  $default,) {final _that = this;
switch (_that) {
case _AspectSentimentModel() when $default != null:
return $default(_that.aspect,_that.sentiment,_that.confidence);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AspectSentimentModel implements AspectSentimentModel {
  const _AspectSentimentModel({required this.aspect, required this.sentiment, required this.confidence});
  factory _AspectSentimentModel.fromJson(Map<String, dynamic> json) => _$AspectSentimentModelFromJson(json);

@override final  String aspect;
@override final  String sentiment;
@override final  double confidence;

/// Create a copy of AspectSentimentModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AspectSentimentModelCopyWith<_AspectSentimentModel> get copyWith => __$AspectSentimentModelCopyWithImpl<_AspectSentimentModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AspectSentimentModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AspectSentimentModel&&(identical(other.aspect, aspect) || other.aspect == aspect)&&(identical(other.sentiment, sentiment) || other.sentiment == sentiment)&&(identical(other.confidence, confidence) || other.confidence == confidence));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,aspect,sentiment,confidence);
}

@override
String toString() {
    return 'AspectSentimentModel(aspect: $aspect, sentiment: $sentiment, confidence: $confidence)';
}


}

/// @nodoc
abstract mixin class _$AspectSentimentModelCopyWith<$Res> implements $AspectSentimentModelCopyWith<$Res> {
  factory _$AspectSentimentModelCopyWith(_AspectSentimentModel value, $Res Function(_AspectSentimentModel) _then) = __$AspectSentimentModelCopyWithImpl;
@override @useResult
$Res call({
 String aspect, String sentiment, double confidence
});




}
/// @nodoc
class __$AspectSentimentModelCopyWithImpl<$Res>
    implements _$AspectSentimentModelCopyWith<$Res> {
  __$AspectSentimentModelCopyWithImpl(this._self, this._then);

  final _AspectSentimentModel _self;
  final $Res Function(_AspectSentimentModel) _then;

/// Create a copy of AspectSentimentModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? aspect = null,Object? sentiment = null,Object? confidence = null,}) {
  return _then(_AspectSentimentModel(
aspect: null == aspect ? _self.aspect : aspect // ignore: cast_nullable_to_non_nullable
as String,sentiment: null == sentiment ? _self.sentiment : sentiment // ignore: cast_nullable_to_non_nullable
as String,confidence: null == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
