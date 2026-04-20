import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../constants/app_colors.dart';
import '../../models/news_model.dart';
import '../../providers/app_providers.dart';
import '../../services/firebase_service.dart';

class NewsDetailScreen extends ConsumerStatefulWidget {
  final String newsId;
  const NewsDetailScreen({super.key, required this.newsId});

  @override
  ConsumerState<NewsDetailScreen> createState() => _NewsDetailScreenState();
}

class _NewsDetailScreenState extends ConsumerState<NewsDetailScreen> {
  PageController? _pageController;
  int _currentIndex = 0;
  List<NewsModel> _newsList = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadNews();
  }

  Future<void> _loadNews() async {
    final feedNews = ref.read(newsFeedProvider).news;

    if (feedNews.isNotEmpty) {
      final idx        = feedNews.indexWhere((n) => n.id == widget.newsId);
      final startIndex = idx >= 0 ? idx : 0;
      _pageController  = PageController(initialPage: startIndex);
      setState(() {
        _newsList     = feedNews;
        _currentIndex = startIndex;
        _loading      = false;
      });
    } else {
      try {
        final news = await FirebaseService.getNewsById(widget.newsId);
        if (mounted && news != null) {
          _pageController = PageController(initialPage: 0);
          setState(() {
            _newsList     = [news];
            _currentIndex = 0;
            _loading      = false;
          });
        }
      } catch (e) {
        if (mounted) {
          _pageController = PageController();
          setState(() { _error = e.toString(); _loading = false; });
        }
      }
    }
  }

  @override
  void dispose() {
    _pageController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(backgroundColor: AppColors.appBarColor),
        body: const Center(
            child: CircularProgressIndicator(color: AppColors.ashokaMaroon)),
      );
    }

    if (_error != null || _newsList.isEmpty || _pageController == null) {
      return Scaffold(
        appBar: AppBar(backgroundColor: AppColors.appBarColor),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline_rounded, size: 56, color: Colors.red),
              const SizedBox(height: 16),
              const Text('Failed to load article',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              const SizedBox(height: 12),
              ElevatedButton(
                  onPressed: () => context.pop(),
                  child: const Text('Go Back')),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark
          ? AppColors.backgroundDark
          : AppColors.background,
      body: Stack(
        children: [
          // ── Vertical PageView — swipe up = next, swipe down = previous ────
          PageView.builder(
            controller: _pageController,
            scrollDirection: Axis.vertical,
            itemCount: _newsList.length,
            onPageChanged: (i) => setState(() => _currentIndex = i),
            itemBuilder: (context, index) => _ArticlePage(
              news: _newsList[index],
              onBack: () => context.pop(),
              isFirst: index == 0,
              isLast:  index == _newsList.length - 1,
            ),
          ),

          // ── Page position indicator on right side ─────────────────────────
          if (_newsList.length > 1)
            Positioned(
              right: 10,
              top: 0,
              bottom: 0,
              child: Center(
                child: _PageDots(
                  current: _currentIndex,
                  total:   _newsList.length.clamp(0, 8),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Single article page ───────────────────────────────────────────────────────
class _ArticlePage extends StatelessWidget {
  final NewsModel news;
  final VoidCallback onBack;
  final bool isFirst;
  final bool isLast;

  const _ArticlePage({
    required this.news,
    required this.onBack,
    required this.isFirst,
    required this.isLast,
  });

  void _share() {
    final preview = news.description.length > 200
        ? '${news.description.substring(0, 200)}...'
        : news.description;
    Share.share('📰 ${news.title}\n\n$preview\n\nRead on Ashoka News!',
        subject: news.title);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Each page is a scrollable article — scroll within article,
    // swipe reaches the edge → triggers PageView transition
    return CustomScrollView(
      // NeverScrollableScrollPhysics on the inner scroll allows
      // PageView to take over at boundaries
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: [
        // ── Collapsing header ───────────────────────────────────────────
        SliverAppBar(
          expandedHeight: news.imageUrl != null ? 240 : 0,
          pinned: true,
          backgroundColor: AppColors.appBarColor,
          leading: Padding(
            padding: const EdgeInsets.all(6),
            child: CircleAvatar(
              backgroundColor: Colors.white.withOpacity(0.25),
              child: IconButton(
                icon: const Icon(Icons.arrow_back_rounded,
                    size: 20, color: Colors.white),
                onPressed: onBack,
              ),
            ),
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 8, top: 6, bottom: 6),
              child: CircleAvatar(
                backgroundColor: Colors.white.withOpacity(0.25),
                child: IconButton(
                  icon: const Icon(Icons.share_rounded,
                      size: 20, color: Colors.white),
                  onPressed: _share,
                ),
              ),
            ),
          ],
          flexibleSpace: news.imageUrl != null
              ? FlexibleSpaceBar(
                  background: CachedNetworkImage(
                    imageUrl: news.imageUrl!,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) => Container(
                        color: AppColors.ashokaMaroon.withOpacity(0.1)),
                  ),
                )
              : null,
        ),

        // ── Article body ────────────────────────────────────────────────
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 30, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Category
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.ashokaMaroon.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: AppColors.ashokaMaroon.withOpacity(0.2)),
                  ),
                  child: Text(
                    news.category.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ashokaMaroon,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Title
                Text(
                  news.title,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white : AppColors.textDark,
                    height: 1.3,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 10),

                // Time
                Row(
                  children: [
                    Icon(Icons.access_time_rounded,
                        size: 13,
                        color: AppColors.ashokaMaroon.withOpacity(0.55)),
                    const SizedBox(width: 4),
                    Text(
                      timeago.format(news.createdAt),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ashokaMaroon.withOpacity(0.55),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                Divider(color: AppColors.ashokaMaroon.withOpacity(0.15)),
                const SizedBox(height: 18),

                // Body text
                Text(
                  news.description,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: isDark
                        ? Colors.white.withOpacity(0.85)
                        : AppColors.textDark.withOpacity(0.85),
                    height: 1.75,
                  ),
                ),
                const SizedBox(height: 28),

                // Share button
                OutlinedButton.icon(
                  onPressed: _share,
                  icon: const Icon(Icons.share_rounded, size: 18),
                  label: const Text('Share this article'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                    foregroundColor: AppColors.ashokaMaroon,
                    side: BorderSide(
                        color: AppColors.ashokaMaroon.withOpacity(0.5)),
                  ),
                ),
                const SizedBox(height: 16),

                // Swipe hint
                Center(
                  child: Column(
                    children: [
                      if (!isFirst)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.keyboard_arrow_down_rounded,
                                size: 16,
                                color:
                                    AppColors.ashokaMaroon.withOpacity(0.35)),
                            Text(
                              ' Swipe down for previous news',
                              style: TextStyle(
                                fontSize: 11,
                                color:
                                    AppColors.ashokaMaroon.withOpacity(0.35),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      if (!isLast)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.keyboard_arrow_up_rounded,
                                size: 16,
                                color:
                                    AppColors.ashokaMaroon.withOpacity(0.35)),
                            Text(
                              ' Swipe up for next news',
                              style: TextStyle(
                                fontSize: 11,
                                color:
                                    AppColors.ashokaMaroon.withOpacity(0.35),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ── Page position dots ────────────────────────────────────────────────────────
class _PageDots extends StatelessWidget {
  final int current;
  final int total;
  const _PageDots({required this.current, required this.total});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.ashokaMaroon.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(
          total,
          (i) => AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.symmetric(vertical: 2.5),
            width: 6,
            height: i == current ? 22 : 6,
            decoration: BoxDecoration(
              color: i == current
                  ? AppColors.ashokaMaroon
                  : AppColors.ashokaMaroon.withOpacity(0.25),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ),
      ),
    );
  }
}

