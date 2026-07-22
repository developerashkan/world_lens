import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/injection/injection_container.dart';
import '../../../../core/theme/colors.dart';
import '../../../../core/widgets/glass_container.dart';
import '../bloc/news_bloc.dart';
import '../widgets/news_card.dart';

class NewsFeedPage extends StatelessWidget {
  const NewsFeedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<NewsBloc>()..add(const FetchNewsEvents(category: 'world')),
      child: const NewsFeedView(),
    );
  }
}

class NewsFeedView extends StatefulWidget {
  const NewsFeedView({super.key});

  @override
  State<NewsFeedView> createState() => _NewsFeedViewState();
}

class _NewsFeedViewState extends State<NewsFeedView> {
  final TextEditingController _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GLOBAL NEWS FEED'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              context.read<NewsBloc>().add(const FetchNewsEvents());
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: GlassContainer(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              borderRadius: 16,
              blur: 20,
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search intelligence...',
                  hintStyle: TextStyle(color: AppColors.textSecondary.withValues(alpha: 0.5)),
                  prefixIcon: Icon(Icons.search_rounded, color: AppColors.textSecondary.withValues(alpha: 0.7)),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 15),
                ),
                onChanged: (value) {
                  context.read<NewsBloc>().add(FetchNewsEvents(query: value));
                },
              ),
            ),
          ),

          // Category Filters
          const SizedBox(
            height: 44,
            child: _CategoryFilterList(),
          ),

          const SizedBox(height: 16),

          // News List
          Expanded(
            child: BlocBuilder<NewsBloc, NewsState>(
              builder: (context, state) {
                if (state is NewsLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is NewsLoaded) {
                  if (state.events.isEmpty) {
                    return const Center(
                      child: Text('No events found', style: TextStyle(color: AppColors.textSecondary)),
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: state.events.length,
                    itemBuilder: (context, index) {
                      return NewsCard(event: state.events[index]);
                    },
                  );
                } else if (state is NewsError) {
                  return Center(
                    child: Text('Error: ${state.message}', style: const TextStyle(color: AppColors.error)),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}

class _CategoryFilterList extends StatelessWidget {
  const _CategoryFilterList();

  static const List<Map<String, dynamic>> _categories = [
    {'label': 'BBC World', 'value': 'world'},
    {'label': 'Politics', 'value': 'politics'},
    {'label': 'Conflict', 'value': 'conflict'},
    {'label': 'Economy', 'value': 'economy'},
    {'label': 'Tech', 'value': 'technology'},
    {'label': 'Energy', 'value': 'energy'},
    {'label': 'Fox News', 'value': 'fox'},
  ];

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NewsBloc, NewsState>(
      builder: (context, state) {
        final selectedCategory = state is NewsLoaded ? state.selectedCategory : null;
        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          scrollDirection: Axis.horizontal,
          itemCount: _categories.length,
          itemBuilder: (context, index) {
            final category = _categories[index];
            final isSelected = selectedCategory == category['value'];
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () {
                  context.read<NewsBloc>().add(FilterNewsByCategory(isSelected ? null : category['value']));
                },
                child: GlassContainer(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  borderRadius: 22,
                  color: isSelected ? Colors.white.withValues(alpha: 0.8) : Colors.white.withValues(alpha: 0.1),
                  border: Border.all(
                    color: isSelected ? Colors.white.withValues(alpha: 0.8) : AppColors.glassBorder,
                    width: 1.5,
                  ),
                  child: Center(
                    child: Text(
                      category['label'],
                      style: TextStyle(
                        color: isSelected ? Colors.black : Colors.white,
                        fontSize: 13,
                        fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
