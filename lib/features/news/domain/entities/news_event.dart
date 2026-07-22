import 'package:freezed_annotation/freezed_annotation.dart';

part 'news_event.freezed.dart';
part 'news_event.g.dart';

@freezed
abstract class NewsEvent with _$NewsEvent {
  const factory NewsEvent({
    required String id,
    required String title,
    required String description,
    required String category,
    required String severity,
    required String country,
    double? latitude,
    double? longitude,
    required DateTime timestamp,
    String? imageUrl,
    String? sourceUrl,
    String? sourceName,
  }) = _NewsEvent;

  factory NewsEvent.fromJson(Map<String, dynamic> json) => _$NewsEventFromJson(json);
}
