import 'package:flutter/foundation.dart';
import '../../domain/entities/news_event.dart';
import '../../domain/repositories/news_repository.dart';
import '../datasources/rss_datasource.dart';
import 'persistent_news_cache.dart';

class NewsRepositoryImpl implements NewsRepository {
  final RssDataSource rssDataSource;
  final PersistentNewsCache cache;

  NewsRepositoryImpl({
    required this.rssDataSource,
    required this.cache,
  });

  @override
  Future<List<NewsEvent>> getNewsEvents({String? category, String? query}) async {
    // Rely solely on RSS with Persistent Caching
    final cacheKey = 'rss_${category ?? 'general'}';
    final cachedData = cache.get(cacheKey);
    
    if (cachedData != null) {
      debugPrint('REPO: Returning cached RSS data for $cacheKey');
      // If there's a search query, filter the cached data
      if (query != null && query.isNotEmpty) {
        return cachedData.where((e) => 
          e.title.toLowerCase().contains(query.toLowerCase()) || 
          e.description.toLowerCase().contains(query.toLowerCase())).toList();
      }
      return cachedData;
    }

    try {
      final rssEvents = await rssDataSource.getNews(category: category);
      if (rssEvents.isNotEmpty) {
        await cache.set(cacheKey, rssEvents);
      }
      
      // If there's a search query, filter the fresh data
      if (query != null && query.isNotEmpty) {
        return rssEvents.where((e) => 
          e.title.toLowerCase().contains(query.toLowerCase()) || 
          e.description.toLowerCase().contains(query.toLowerCase())).toList();
      }
      
      return rssEvents;
    } catch (e) {
      debugPrint('REPO: RSS fetch failed. Error: $e');
      return [];
    }
  }

  @override
  Future<NewsEvent> getNewsEventById(String id) async {
    final events = await getNewsEvents();
    return events.firstWhere((event) => event.id == id);
  }
}
