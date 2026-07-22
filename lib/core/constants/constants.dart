import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConstants {
  static String get appName => dotenv.get('APP_NAME');

  // RSS Feeds
  static Map<String, String> get rssFeeds => {
        'world': dotenv.get('RSS_WORLD'),
        'politics': dotenv.get('RSS_POLITICS'),
        'business': dotenv.get('RSS_BUSINESS'),
        'economy': dotenv.get('RSS_BUSINESS'),
        'technology': dotenv.get('RSS_TECHNOLOGY'),
        'science': dotenv.get('RSS_SCIENCE'),
        'health': dotenv.get('RSS_HEALTH'),
        'general': dotenv.get('RSS_GENERAL'),
        'usa': dotenv.get('RSS_USA'),
        'fox': dotenv.get('RSS_FOX'),
        'conflict': dotenv.get('RSS_CONFLICT'),
        'energy': dotenv.get('RSS_ENERGY'),
      };

  // Financial APIs
  static String get coinGeckoBaseUrl => dotenv.get('COINGECKO_BASE_URL');
  static String get exchangeRateBaseUrl => dotenv.get('EXCHANGE_RATE_BASE_URL');

  // USGS (Earthquakes / Globe Markers)
  static String get usgsBaseUrl => dotenv.get('USGS_BASE_URL');

  static double get globeRotationSpeed =>
      double.tryParse(dotenv.get('GLOBE_ROTATION_SPEED')) ?? 0.005;
}