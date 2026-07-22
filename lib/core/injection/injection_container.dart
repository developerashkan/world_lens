import 'package:get_it/get_it.dart';
import '../api/api_client.dart';

// News
import '../../features/news/presentation/bloc/news_bloc.dart';
import '../../features/news/domain/repositories/news_repository.dart';
import '../../features/news/data/repositories/news_repository_impl.dart';
import '../../features/news/data/datasources/rss_datasource.dart';
import '../../features/news/data/repositories/persistent_news_cache.dart';

// Country
import '../../features/country/domain/repositories/country_repository.dart';
import '../../features/country/data/repositories/country_repository_impl.dart';
import '../../features/country/presentation/bloc/country_bloc.dart';

// Earth / Disasters
import '../../features/earth/domain/repositories/earth_repository.dart';
import '../../features/earth/data/repositories/earth_repository_impl.dart';

// Driving Mode
import '../../features/driving/domain/services/stt_service.dart';
import '../../features/driving/domain/services/tts_service.dart';
import '../../features/driving/domain/services/voice_command_parser.dart';
import '../../features/driving/presentation/bloc/driving_mode_bloc.dart';

// Finance
import '../../features/finance/domain/repositories/finance_repository.dart';
import '../../features/finance/data/repositories/finance_repository_impl.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // Core
  sl.registerLazySingleton(() => ApiClient());
  
  // News Persistence
  final newsCache = PersistentNewsCache();
  await newsCache.init();
  sl.registerLazySingleton(() => newsCache);

  // Data Sources
  sl.registerLazySingleton(() => RssDataSource(apiClient: sl()));

  // Repositories
  sl.registerLazySingleton<NewsRepository>(
      () => NewsRepositoryImpl(
        rssDataSource: sl(),
        cache: sl(),
      ));
      
  sl.registerLazySingleton<CountryRepository>(
      () => CountryRepositoryImpl(apiClient: sl()));
  sl.registerLazySingleton<EarthRepository>(
      () => EarthRepositoryImpl(apiClient: sl()));
  sl.registerLazySingleton<FinanceRepository>(
      () => FinanceRepositoryImpl(apiClient: sl()));

  // Driving Mode Infrastructure
  sl.registerLazySingleton(() => TtsService());
  sl.registerLazySingleton(() => SttService());
  sl.registerLazySingleton(() => VoiceCommandParser());

  // BLoCs
  sl.registerFactory(() => NewsBloc(repository: sl()));
  sl.registerFactory(() => CountryBloc(repository: sl()));
  sl.registerFactory(() => DrivingModeBloc(
    newsRepository: sl(),
    sttService: sl(),
    ttsService: sl(),
    parser: sl(),
  ));
}
