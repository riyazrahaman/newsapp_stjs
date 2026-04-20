import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../constants/app_colors.dart';
import '../../providers/app_providers.dart';
import '../../widgets/news_card.dart';
import '../../widgets/category_filter_bar.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(newsFeedProvider.notifier).loadInitial();
    });

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 300) {
        ref.read(newsFeedProvider.notifier).loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final feedState = ref.watch(newsFeedProvider);
    final isDark    = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      // ── App Bar with Ashoka branding ──────────────────────────────────────
      appBar: AppBar(
        backgroundColor: AppColors.appBarColor,
        elevation: 0,
        title: Row(
          children: [
            // Ashoka logo in app bar
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  'assets/images/ashoka_logo.png',
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const _AshokaIconFallback(),
                ),
              ),
            ),
            const SizedBox(width: 10),
            // App name
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Ashoka News',
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    letterSpacing: -0.3,
                  ),
                ),
                Text(
                  "Women's Engineering College",
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Colors.white70,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded, color: Colors.white),
            onPressed: () => showSearch(
              context: context,
              delegate: _NewsSearchDelegate(ref),
            ),
          ),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: () => ref.read(newsFeedProvider.notifier).refresh(),
        color: AppColors.ashokaMaroon,
        child: CustomScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Category filter bar
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: CategoryFilterBar(),
              ),
            ),

            // Loading state
            if (feedState.isLoading)
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, __) => const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: NewsCardSkeleton(),
                  ),
                  childCount: 6,
                ),
              )

            // Error state
            else if (feedState.error != null && feedState.news.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.wifi_off_rounded,
                          size: 56,
                          color: AppColors.ashokaMaroon.withOpacity(0.4)),
                      const SizedBox(height: 16),
                      const Text('Failed to load news',
                          style: TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 16)),
                      const SizedBox(height: 8),
                      const Text('Pull down to retry'),
                    ],
                  ),
                ),
              )

            // Empty state
            else if (feedState.news.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.article_rounded,
                          size: 56,
                          color: AppColors.ashokaMaroon.withOpacity(0.4)),
                      const SizedBox(height: 16),
                      const Text('No news available',
                          style: TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 16)),
                    ],
                  ),
                ),
              )

            // News list
            else ...[
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) => Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 6),
                    child: NewsCard(
                      news: feedState.news[i],
                      onTap: () =>
                          context.push('/news/${feedState.news[i].id}'),
                    ),
                  ),
                  childCount: feedState.news.length,
                ),
              ),

              // Load more indicator
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: feedState.isLoadingMore
                      ? Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: AppColors.ashokaMaroon,
                            ),
                          ),
                        )
                      : !feedState.hasMore
                          ? Center(
                              child: Text(
                                'All news loaded',
                                style: TextStyle(
                                  color: AppColors.ashokaMaroon.withOpacity(0.4),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Ashoka logo fallback icon ─────────────────────────────────────────────────
class _AshokaIconFallback extends StatelessWidget {
  const _AshokaIconFallback();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: const Center(
        child: Text(
          'A',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            color: AppColors.ashokaMaroon,
            fontFamily: 'Nunito',
          ),
        ),
      ),
    );
  }
}

// ── Search delegate ───────────────────────────────────────────────────────────
class _NewsSearchDelegate extends SearchDelegate<String> {
  final WidgetRef ref;
  _NewsSearchDelegate(this.ref);

  @override
  String get searchFieldLabel => 'Search news...';

  @override
  ThemeData appBarTheme(BuildContext context) {
    return Theme.of(context).copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.appBarColor,
        foregroundColor: Colors.white,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        hintStyle: TextStyle(color: Colors.white60),
      ),
    );
  }

  @override
  List<Widget> buildActions(BuildContext context) => [
    IconButton(
        icon: const Icon(Icons.clear, color: Colors.white),
        onPressed: () => query = ''),
  ];

  @override
  Widget buildLeading(BuildContext context) => IconButton(
      icon: const Icon(Icons.arrow_back, color: Colors.white),
      onPressed: () => close(context, ''));

  @override
  Widget buildResults(BuildContext context) => _buildSearchResults(context);

  @override
  Widget buildSuggestions(BuildContext context) => _buildSearchResults(context);

  Widget _buildSearchResults(BuildContext context) {
    if (query.isEmpty) {
      return const Center(child: Text('Type to search news...'));
    }

    final allNews = ref.read(newsFeedProvider).news;
    final results = allNews
        .where((n) =>
            n.title.toLowerCase().contains(query.toLowerCase()) ||
            n.description.toLowerCase().contains(query.toLowerCase()))
        .toList();

    if (results.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_rounded,
                size: 48, color: AppColors.ashokaMaroon.withOpacity(0.4)),
            const SizedBox(height: 12),
            const Text('No results found',
                style: TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: results.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (_, i) => NewsCard(
        news: results[i],
        onTap: () {
          close(context, '');
          context.push('/news/${results[i].id}');
        },
      ),
    );
  }
}
