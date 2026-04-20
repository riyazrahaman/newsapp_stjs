import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../constants/app_colors.dart';
import '../../models/news_model.dart';
import '../../providers/app_providers.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ── Read directly from news stream — works without Cloud Functions ────────
    final newsAsync = ref.watch(newsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.appBarColor,
        title: const Text('Notifications',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: newsAsync.when(
        loading: () => ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: 6,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (_, __) => const _NotificationSkeleton(),
        ),
        error: (e, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline_rounded,
                  size: 48, color: AppColors.ashokaRed),
              const SizedBox(height: 12),
              const Text('Failed to load notifications',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => ref.refresh(newsStreamProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (newsList) {
          if (newsList.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_off_rounded,
                      size: 64,
                      color: AppColors.ashokaMaroon.withOpacity(0.3)),
                  const SizedBox(height: 16),
                  const Text('No notifications yet',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Text(
                    "You'll see news alerts here",
                    style: TextStyle(
                        color: AppColors.ashokaMaroon.withOpacity(0.5),
                        fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: newsList.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) => _NotificationCard(
              news: newsList[i],
              onTap: () => context.push('/news/${newsList[i].id}'),
            ),
          );
        },
      ),
    );
  }
}

// ── Individual notification card ─────────────────────────────────────────────
class _NotificationCard extends StatelessWidget {
  final NewsModel news;
  final VoidCallback onTap;

  const _NotificationCard({required this.news, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // News image or icon
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: news.imageUrl != null
                    ? CachedNetworkImage(
                        imageUrl: news.imageUrl!,
                        width: 52,
                        height: 52,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) =>
                            _defaultIcon(),
                      )
                    : _defaultIcon(),
              ),
              const SizedBox(width: 12),

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Category badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.ashokaMaroon.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        news.category.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ashokaMaroon,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),

                    // Title
                    Text(
                      news.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? AppColors.textLight
                            : AppColors.textDark,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 4),

                    // Description preview
                    Text(
                      news.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.ashokaMaroon.withOpacity(0.55),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 5),

                    // Timestamp
                    Row(
                      children: [
                        Icon(Icons.access_time_rounded,
                            size: 11,
                            color: AppColors.ashokaMaroon.withOpacity(0.5)),
                        const SizedBox(width: 3),
                        Text(
                          timeago.format(news.createdAt),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.ashokaMaroon.withOpacity(0.5),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Arrow
              Icon(Icons.chevron_right_rounded,
                  color: AppColors.ashokaMaroon.withOpacity(0.3), size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _defaultIcon() => Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: AppColors.ashokaMaroon.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.notifications_rounded,
            color: AppColors.ashokaMaroon, size: 26),
      );
}

// ── Skeleton loader ───────────────────────────────────────────────────────────
class _NotificationSkeleton extends StatelessWidget {
  const _NotificationSkeleton();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base   = isDark ? const Color(0xFF334155) : Colors.grey[300]!;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                    color: base,
                    borderRadius: BorderRadius.circular(12))),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                      height: 10,
                      width: 60,
                      decoration: BoxDecoration(
                          color: base,
                          borderRadius: BorderRadius.circular(4))),
                  const SizedBox(height: 7),
                  Container(
                      height: 13,
                      width: double.infinity,
                      decoration: BoxDecoration(
                          color: base,
                          borderRadius: BorderRadius.circular(6))),
                  const SizedBox(height: 5),
                  Container(
                      height: 11,
                      width: 180,
                      decoration: BoxDecoration(
                          color: base,
                          borderRadius: BorderRadius.circular(6))),
                  const SizedBox(height: 7),
                  Container(
                      height: 10,
                      width: 80,
                      decoration: BoxDecoration(
                          color: base,
                          borderRadius: BorderRadius.circular(4))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

