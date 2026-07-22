import '../entities/news_event.dart';

abstract class NewsRepository {
  Future<List<NewsEvent>> getNewsEvents({
    String? category,
    String? query,
  });
  
  Future<NewsEvent> getNewsEventById(String id);
}
