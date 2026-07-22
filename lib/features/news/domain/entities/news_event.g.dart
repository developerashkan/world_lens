// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'news_event.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NewsEvent _$NewsEventFromJson(Map<String, dynamic> json) => _NewsEvent(
  id: json['id'] as String,
  title: json['title'] as String,
  description: json['description'] as String,
  category: json['category'] as String,
  severity: json['severity'] as String,
  country: json['country'] as String,
  latitude: (json['latitude'] as num?)?.toDouble(),
  longitude: (json['longitude'] as num?)?.toDouble(),
  timestamp: DateTime.parse(json['timestamp'] as String),
  imageUrl: json['imageUrl'] as String?,
  sourceUrl: json['sourceUrl'] as String?,
  sourceName: json['sourceName'] as String?,
);

Map<String, dynamic> _$NewsEventToJson(_NewsEvent instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'category': instance.category,
      'severity': instance.severity,
      'country': instance.country,
      'latitude': instance.latitude,
      'longitude': instance.longitude,
      'timestamp': instance.timestamp.toIso8601String(),
      'imageUrl': instance.imageUrl,
      'sourceUrl': instance.sourceUrl,
      'sourceName': instance.sourceName,
    };
