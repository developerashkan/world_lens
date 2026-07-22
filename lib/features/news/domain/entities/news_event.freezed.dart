// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'news_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NewsEvent {

 String get id; String get title; String get description; String get category; String get severity; String get country; double? get latitude; double? get longitude; DateTime get timestamp; String? get imageUrl; String? get sourceUrl; String? get sourceName;
/// Create a copy of NewsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NewsEventCopyWith<NewsEvent> get copyWith => _$NewsEventCopyWithImpl<NewsEvent>(this as NewsEvent, _$identity);

  /// Serializes this NewsEvent to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NewsEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.category, category) || other.category == category)&&(identical(other.severity, severity) || other.severity == severity)&&(identical(other.country, country) || other.country == country)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.timestamp, timestamp) || other.timestamp == timestamp)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.sourceUrl, sourceUrl) || other.sourceUrl == sourceUrl)&&(identical(other.sourceName, sourceName) || other.sourceName == sourceName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,description,category,severity,country,latitude,longitude,timestamp,imageUrl,sourceUrl,sourceName);

@override
String toString() {
  return 'NewsEvent(id: $id, title: $title, description: $description, category: $category, severity: $severity, country: $country, latitude: $latitude, longitude: $longitude, timestamp: $timestamp, imageUrl: $imageUrl, sourceUrl: $sourceUrl, sourceName: $sourceName)';
}


}

/// @nodoc
abstract mixin class $NewsEventCopyWith<$Res>  {
  factory $NewsEventCopyWith(NewsEvent value, $Res Function(NewsEvent) _then) = _$NewsEventCopyWithImpl;
@useResult
$Res call({
 String id, String title, String description, String category, String severity, String country, double? latitude, double? longitude, DateTime timestamp, String? imageUrl, String? sourceUrl, String? sourceName
});




}
/// @nodoc
class _$NewsEventCopyWithImpl<$Res>
    implements $NewsEventCopyWith<$Res> {
  _$NewsEventCopyWithImpl(this._self, this._then);

  final NewsEvent _self;
  final $Res Function(NewsEvent) _then;

/// Create a copy of NewsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? description = null,Object? category = null,Object? severity = null,Object? country = null,Object? latitude = freezed,Object? longitude = freezed,Object? timestamp = null,Object? imageUrl = freezed,Object? sourceUrl = freezed,Object? sourceName = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,severity: null == severity ? _self.severity : severity // ignore: cast_nullable_to_non_nullable
as String,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,timestamp: null == timestamp ? _self.timestamp : timestamp // ignore: cast_nullable_to_non_nullable
as DateTime,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,sourceUrl: freezed == sourceUrl ? _self.sourceUrl : sourceUrl // ignore: cast_nullable_to_non_nullable
as String?,sourceName: freezed == sourceName ? _self.sourceName : sourceName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [NewsEvent].
extension NewsEventPatterns on NewsEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NewsEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NewsEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NewsEvent value)  $default,){
final _that = this;
switch (_that) {
case _NewsEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NewsEvent value)?  $default,){
final _that = this;
switch (_that) {
case _NewsEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String description,  String category,  String severity,  String country,  double? latitude,  double? longitude,  DateTime timestamp,  String? imageUrl,  String? sourceUrl,  String? sourceName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NewsEvent() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.category,_that.severity,_that.country,_that.latitude,_that.longitude,_that.timestamp,_that.imageUrl,_that.sourceUrl,_that.sourceName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String description,  String category,  String severity,  String country,  double? latitude,  double? longitude,  DateTime timestamp,  String? imageUrl,  String? sourceUrl,  String? sourceName)  $default,) {final _that = this;
switch (_that) {
case _NewsEvent():
return $default(_that.id,_that.title,_that.description,_that.category,_that.severity,_that.country,_that.latitude,_that.longitude,_that.timestamp,_that.imageUrl,_that.sourceUrl,_that.sourceName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String description,  String category,  String severity,  String country,  double? latitude,  double? longitude,  DateTime timestamp,  String? imageUrl,  String? sourceUrl,  String? sourceName)?  $default,) {final _that = this;
switch (_that) {
case _NewsEvent() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.category,_that.severity,_that.country,_that.latitude,_that.longitude,_that.timestamp,_that.imageUrl,_that.sourceUrl,_that.sourceName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _NewsEvent implements NewsEvent {
  const _NewsEvent({required this.id, required this.title, required this.description, required this.category, required this.severity, required this.country, this.latitude, this.longitude, required this.timestamp, this.imageUrl, this.sourceUrl, this.sourceName});
  factory _NewsEvent.fromJson(Map<String, dynamic> json) => _$NewsEventFromJson(json);

@override final  String id;
@override final  String title;
@override final  String description;
@override final  String category;
@override final  String severity;
@override final  String country;
@override final  double? latitude;
@override final  double? longitude;
@override final  DateTime timestamp;
@override final  String? imageUrl;
@override final  String? sourceUrl;
@override final  String? sourceName;

/// Create a copy of NewsEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NewsEventCopyWith<_NewsEvent> get copyWith => __$NewsEventCopyWithImpl<_NewsEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$NewsEventToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _NewsEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.category, category) || other.category == category)&&(identical(other.severity, severity) || other.severity == severity)&&(identical(other.country, country) || other.country == country)&&(identical(other.latitude, latitude) || other.latitude == latitude)&&(identical(other.longitude, longitude) || other.longitude == longitude)&&(identical(other.timestamp, timestamp) || other.timestamp == timestamp)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.sourceUrl, sourceUrl) || other.sourceUrl == sourceUrl)&&(identical(other.sourceName, sourceName) || other.sourceName == sourceName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,description,category,severity,country,latitude,longitude,timestamp,imageUrl,sourceUrl,sourceName);

@override
String toString() {
  return 'NewsEvent(id: $id, title: $title, description: $description, category: $category, severity: $severity, country: $country, latitude: $latitude, longitude: $longitude, timestamp: $timestamp, imageUrl: $imageUrl, sourceUrl: $sourceUrl, sourceName: $sourceName)';
}


}

/// @nodoc
abstract mixin class _$NewsEventCopyWith<$Res> implements $NewsEventCopyWith<$Res> {
  factory _$NewsEventCopyWith(_NewsEvent value, $Res Function(_NewsEvent) _then) = __$NewsEventCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String description, String category, String severity, String country, double? latitude, double? longitude, DateTime timestamp, String? imageUrl, String? sourceUrl, String? sourceName
});




}
/// @nodoc
class __$NewsEventCopyWithImpl<$Res>
    implements _$NewsEventCopyWith<$Res> {
  __$NewsEventCopyWithImpl(this._self, this._then);

  final _NewsEvent _self;
  final $Res Function(_NewsEvent) _then;

/// Create a copy of NewsEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? description = null,Object? category = null,Object? severity = null,Object? country = null,Object? latitude = freezed,Object? longitude = freezed,Object? timestamp = null,Object? imageUrl = freezed,Object? sourceUrl = freezed,Object? sourceName = freezed,}) {
  return _then(_NewsEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,severity: null == severity ? _self.severity : severity // ignore: cast_nullable_to_non_nullable
as String,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String,latitude: freezed == latitude ? _self.latitude : latitude // ignore: cast_nullable_to_non_nullable
as double?,longitude: freezed == longitude ? _self.longitude : longitude // ignore: cast_nullable_to_non_nullable
as double?,timestamp: null == timestamp ? _self.timestamp : timestamp // ignore: cast_nullable_to_non_nullable
as DateTime,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as String?,sourceUrl: freezed == sourceUrl ? _self.sourceUrl : sourceUrl // ignore: cast_nullable_to_non_nullable
as String?,sourceName: freezed == sourceName ? _self.sourceName : sourceName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
