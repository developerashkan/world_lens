import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:world_lens/features/driving/presentation/widgets/three_d_car_icon.dart';
import '../../../../core/injection/injection_container.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/widgets/glass_container.dart';
import '../../../news/domain/entities/news_event.dart';
import '../../../news/presentation/bloc/news_bloc.dart';
import '../widgets/earth_globe_webview.dart';

class EarthDashboardPage extends StatelessWidget {
  const EarthDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<NewsBloc>()..add(const FetchNewsEvents(category: 'politics')),
      child: const EarthDashboardView(),
    );
  }
}

class EarthDashboardView extends StatefulWidget {
  const EarthDashboardView({super.key});

  @override
  State<EarthDashboardView> createState() => _EarthDashboardViewState();
}

class _EarthDashboardViewState extends State<EarthDashboardView> {
  final GlobalKey<EarthGlobeWebViewState> _globeKey = GlobalKey();
  bool _isGlobeReady = false;
  bool _shouldInitializeGlobe = false;
  List<NewsEvent> _allNewsEvents = [];
  DateTime? _lastMarkerClickTime;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) {
        setState(() {
          _shouldInitializeGlobe = true;
        });
      }
    });
  }

  void _pushMarkers(List<NewsEvent> events) {
    if (!_isGlobeReady) return;

    // Performance Optimization: Check if markers actually changed before pushing to WebView
    final newMarkers = events.where((e) => e.latitude != null && e.longitude != null).map((e) => {'id': e.id, 'lat': e.latitude, 'lng': e.longitude, 'color': _getCategoryHex(e.category), 'label': e.title}).toList();

    debugPrint('DASHBOARD: Attempting to push ${newMarkers.length} markers');
    _globeKey.currentState?.addMarkers(newMarkers);
  }

  final List<Map<String, dynamic>> _categories = [
    {'label': 'Politics', 'value': 'politics', 'color': AppColors.politics},
    {'label': 'Conflict', 'value': 'conflict', 'color': AppColors.conflict},
    {'label': 'BBC World', 'value': 'world', 'color': AppColors.bbc},
    {'label': 'Fox News', 'value': 'fox', 'color': AppColors.fox},
    {'label': 'Economy', 'value': 'economy', 'color': AppColors.economy},
    {'label': 'Tech', 'value': 'technology', 'color': AppColors.technology},
  ];

  @override
  Widget build(BuildContext context) {
    return BlocListener<NewsBloc, NewsState>(
      listener: (context, state) {
        if (state is NewsLoaded) {
          setState(() {
            _allNewsEvents = state.events;
          });
          _pushMarkers(state.events);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Stack(
          children: [
            // 3D Globe with performance optimization
            if (_shouldInitializeGlobe)
              RepaintBoundary(
                child: AnimatedOpacity(
                  opacity: _isGlobeReady ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 800),
                  child: Container(
                    // Container for globe to keep it dark for contrast
                    color: const Color(0xFF0B0E14),
                    child: EarthGlobeWebView(
                      key: _globeKey,
                      onPageLoaded: () {
                        if (mounted) {
                          final state = context.read<NewsBloc>().state;
                          setState(() {
                            _isGlobeReady = true;
                            if (state is NewsLoaded) {
                              _allNewsEvents = state.events;
                            }
                          });

                          if (state is NewsLoaded) {
                            _pushMarkers(state.events);
                          }
                        }
                      },
                      onMarkerClick: (id) {
                        final now = DateTime.now();
                        if (_lastMarkerClickTime != null && now.difference(_lastMarkerClickTime!) < const Duration(milliseconds: 500)) {
                          return;
                        }
                        _lastMarkerClickTime = now;

                        // Use local events first, but fallback to Bloc state to be safe
                        var targetEvent = _allNewsEvents.where((e) => e.id == id).firstOrNull;

                        if (targetEvent == null) {
                          final state = context.read<NewsBloc>().state;
                          if (state is NewsLoaded) {
                            targetEvent = state.events.where((e) => e.id == id).firstOrNull;
                          }
                        }

                        if (targetEvent != null) {
                          _showEventDetails(targetEvent);
                        }
                      },
                    ),
                  ),
                ),
              ),

            // Loading Indicator while globe initializes
            if (!_isGlobeReady)
              const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: AppColors.politics),
                    SizedBox(height: 16),
                    Text(
                      'INITIALIZING TERRA INTELLIGENCE...',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),

            // Header: App Title & Event Counter
            Positioned(
              top: 60,
              left: 20,
              right: 20,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'World Lens',
                            style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.2),
                          ),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: const Text('Global Intelligence Dashboard', style: TextStyle(color: Colors.white70, fontSize: 12)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  _buildDrivingModeToggle(context),
                  const SizedBox(width: 12),
                  _buildEventCounter(context),
                ],
              ),
            ),

            // Bottom: Category Filters
            Positioned(
              bottom: 160, // Moved up to account for floating navbar
              left: 0,
              right: 0,
              child: Opacity(
                opacity: 0.75,
                child: SizedBox(
                  height: 50,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    scrollDirection: Axis.horizontal,
                    itemCount: _categories.length,
                    itemBuilder: (context, index) {
                      final category = _categories[index];
                      return Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: BlocBuilder<NewsBloc, NewsState>(
                          builder: (context, state) {
                            final isSelected = state is NewsLoaded && state.selectedCategory == category['value'];
                            return _buildFilterChip(category, isSelected);
                          },
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrivingModeToggle(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(AppRouter.driving),
      child: GlassContainer(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        borderRadius: 24,
        blur: 20,
        color: Colors.black.withValues(alpha: 0.3),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        child: ThreeDCarIcon(size: 20),
      ),
    );
  }

  Widget _buildEventCounter(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(AppRouter.news),
      child: GlassContainer(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        borderRadius: 24,
        blur: 20,
        color: Colors.black.withValues(alpha: 0.3),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        child: BlocBuilder<NewsBloc, NewsState>(
          builder: (context, state) {
            int count = 0;
            if (state is NewsLoaded) count = state.events.length;
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: Colors.greenAccent,
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: Colors.greenAccent, blurRadius: 4)],
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '$count LIVE',
                  style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.white, fontSize: 11, letterSpacing: 0.5),
                ),
                const SizedBox(width: 10),
                Icon(Icons.arrow_forward_ios_rounded, size: 10, color: Colors.white.withValues(alpha: 0.6)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildFilterChip(Map<String, dynamic> category, bool isSelected) {
    return GestureDetector(
      onTap: () {
        context.read<NewsBloc>().add(FilterNewsByCategory(isSelected ? null : category['value']));
      },
      child: GlassContainer(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        borderRadius: 25,
        blur: 20,
        color: isSelected ? Colors.black : Colors.black.withValues(alpha: 0.5),
        border: Border.all(color: isSelected ? Colors.white : Colors.transparent, width: 1.5),
        child: Center(
          child: Text(
            category['label'].toUpperCase(),
            style: TextStyle(color: isSelected ? Colors.white : Colors.white, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 0.5),
          ),
        ),
      ),
    );
  }

  String _getCategoryHex(String category) {
    switch (category.toLowerCase()) {
      case 'conflict':
        return '#F85149';
      case 'disaster':
        return '#F0883E';
      case 'politics':
        return '#2F81F7';
      case 'world':
        return '#B90000'; // BBC
      case 'fox':
        return '#003366';
      case 'economy':
        return '#7EE787';
      case 'technology':
        return '#D2A8FF';
      case 'energy':
        return '#E3B341';
      default:
        return '#2F81F7';
    }
  }

  void _showEventDetails(NewsEvent event) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      elevation: 0,
      isScrollControlled: true,
      builder: (context) {
        return GlassContainer(
          borderRadius: 40,
          blur: 40,
          color: Colors.black.withValues(alpha: 0.85),
          // Dark liquid glass for white text
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 30),
          padding: const EdgeInsets.only(bottom: 10),
          child: DraggableScrollableSheet(
            initialChildSize: 0.5,
            minChildSize: 0.3,
            maxChildSize: 0.85,
            expand: false,
            builder: (context, scrollController) {
              return SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.all(28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 28),
                    Row(
                      children: [
                        _categoryTag(category: event.category),
                        const Spacer(),
                        Text(
                          DateFormat('MMM dd, HH:mm').format(event.timestamp),
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 11, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      event.title,
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.white, height: 1.2, letterSpacing: -0.5),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Icon(Icons.location_on_rounded, color: _getCategoryColor(event.category).withValues(alpha: 0.8), size: 16),
                        const SizedBox(width: 6),
                        Text(
                          event.country.toUpperCase(),
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 0.5),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    Text(
                      'SITUATION ANALYSIS',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.5, color: Colors.white.withValues(alpha: 0.4)),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      event.description,
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.9), height: 1.6, fontSize: 15, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  // Helper for bottom sheet category tag
  Widget _categoryTag({required String category}) {
    final color = _getCategoryColor(category);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(
        category.toUpperCase(),
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.5),
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'conflict':
        return AppColors.conflict;
      case 'disaster':
        return AppColors.disaster;
      case 'politics':
        return AppColors.politics;
      case 'world':
        return AppColors.bbc;
      case 'fox':
        return AppColors.fox;
      case 'economy':
        return AppColors.economy;
      case 'technology':
        return AppColors.technology;
      case 'energy':
        return AppColors.energy;
      default:
        return AppColors.politics;
    }
  }
}
