import 'package:dart_rss/dart_rss.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/api/api_client.dart';
import '../../../../core/constants/constants.dart';
import '../../../../core/constants/country_coords.dart';
import '../../domain/entities/news_event.dart';

class RssDataSource {
  final ApiClient apiClient;

  RssDataSource({required this.apiClient});

  Future<List<NewsEvent>> getNews({String? category}) async {
    final rssKey = category ?? 'general';
    final url = AppConstants.rssFeeds[rssKey] ?? AppConstants.rssFeeds['general']!;
    
    try {
      final response = await _fetchWithRetry(url);
      if (response.statusCode == 200) {
        final feed = RssFeed.parse(response.data);
        final List<NewsEvent> events = [];
        
        // Extract source name from feed title or fallback to key
        var sourceName = feed.title ?? '${rssKey[0].toUpperCase()}${rssKey.substring(1)} News';
        
        // Explicitly identify major sources
        if (url.contains('bbci.co.uk')) {
          sourceName = 'BBC News';
        } else if (url.contains('foxnews.com')) {
          sourceName = 'Fox News';
        }

        for (var item in feed.items) {
          events.addAll(_mapRssItemToEvents(item, rssKey, sourceName));
        }
        return events;
      }
    } catch (e) {
      debugPrint('RSS_SOURCE: Fetch failed for $url. Error: $e');
      rethrow;
    }
    return [];
  }

  Future<Response> _fetchWithRetry(String url, {int retries = 3}) async {
    int attempt = 0;
    while (attempt < retries) {
      try {
        return await apiClient.dio.get(url, options: Options(responseType: ResponseType.plain));
      } catch (e) {
        attempt++;
        if (attempt >= retries) rethrow;
        // True exponential backoff: 2s, 4s, 8s
        final delaySeconds = 1 << attempt; // 2, 4, 8
        await Future.delayed(Duration(seconds: delaySeconds));
      }
    }
    throw Exception('Failed after $retries retries');
  }

  List<NewsEvent> _mapRssItemToEvents(RssItem item, String category, String sourceName) {
    final List<NewsEvent> events = [];
    var title = _cleanHtmlContent(item.title ?? '');
    var description = _cleanHtmlContent(item.description ?? '');

    final fullText = '$title $description'.toLowerCase();
    
    var mentionedCountries = CountryCoords.detectCountries(fullText);
    
    if (mentionedCountries.isEmpty) {
      mentionedCountries = {'Global'};
    }

    for (var countryName in mentionedCountries) {
      final coords = CountryCoords.getCoords(countryName);
      events.add(NewsEvent(
        id: '${item.guid ?? item.link}_$countryName',
        title: title,
        description: description,
        category: category,
        severity: 'medium',
        country: countryName == 'Global' ? 'International' : countryName[0].toUpperCase() + countryName.substring(1),
        latitude: coords?[0],
        longitude: coords?[1],
        timestamp: item.pubDate != null ? DateTime.tryParse(item.pubDate!) ?? DateTime.now() : DateTime.now(),
        imageUrl: (item.media?.contents.isNotEmpty ?? false) 
            ? item.media!.contents.first.url 
            : _extractImageUrl(item.description ?? ''),
        sourceUrl: item.link,
        sourceName: sourceName,
      ));
    }
    return events;
  }

  String _cleanHtmlContent(String html) {
    if (html.isEmpty) return html;
    
    // 1. Remove HTML tags
    var clean = html.replaceAll(RegExp(r'<[^>]*>|&nbsp;'), ' ');
    
    // 2. Decode basic entities
    clean = clean
        .replaceAll('&quot;', '"')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&#39;', "'")
        .replaceAll('&rsquo;', "'")
        .replaceAll('&lsquo;', "'")
        .replaceAll('&rdquo;', '"')
        .replaceAll('&ldquo;', '"');

    // 3. Normalize whitespace
    return clean.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  String? _extractImageUrl(String description) {
    final imgRegex = RegExp(r'<img[^>]+src="([^">]+)"');
    final match = imgRegex.firstMatch(description);
    return match?.group(1);
  }
}
