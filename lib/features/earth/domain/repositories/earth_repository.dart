import '../../../news/domain/entities/news_event.dart';

abstract class EarthRepository {
  Future<List<NewsEvent>> getGlobalConflictEvents();
}
