import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/earth/presentation/pages/earth_dashboard_page.dart';
import '../../features/news/presentation/pages/news_feed_page.dart';
import '../../features/country/presentation/pages/country_detail_page.dart';
import '../../features/finance/presentation/pages/finance_dashboard_page.dart';
import '../../features/earth/presentation/pages/main_shell_page.dart';
import '../../features/driving/presentation/pages/driving_mode_page.dart';

class AppRouter {
  static const String earth = '/';
  static const String news = '/news';
  static const String country = '/country/:id';
  static const String finance = '/finance';
  static const String driving = '/driving';

  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();

  static final router = GoRouter(
    initialLocation: earth,
    navigatorKey: _rootNavigatorKey,
    routes: [
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          return MainShellPage(child: child);
        },
        routes: [
          GoRoute(
            path: earth,
            builder: (context, state) => const EarthDashboardPage(),
          ),
          GoRoute(
            path: news,
            builder: (context, state) => const NewsFeedPage(),
          ),
          GoRoute(
            path: finance,
            builder: (context, state) => const FinanceDashboardPage(),
          ),
        ],
      ),
      // Country Detail is outside the shell (full screen)
      GoRoute(
        path: country,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return CountryDetailPage(countryId: id);
        },
      ),
      GoRoute(
        path: driving,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const DrivingModePage(),
      ),
    ],
  );
}
