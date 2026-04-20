import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../constants/app_colors.dart';
import '../providers/app_providers.dart';

const _categories = [
  ('all',           'All'),
  ('general',       'General'),
  ('academics',     'Academics'),
  ('events',        'Events'),
  ('sports',        'Sports'),
  ('campus',        'Campus'),
  ('placements',    'Placements'),
  ('announcements', 'Announcements'),
  ('achievements',  'Achievements'),
];

class CategoryFilterBar extends ConsumerWidget {
  const CategoryFilterBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedCategoryProvider) ?? 'all';
    final isDark   = Theme.of(context).brightness == Brightness.dark;

    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final (value, label) = _categories[i];
          final isActive = selected == value;
          return GestureDetector(
            onTap: () {
              ref.read(selectedCategoryProvider.notifier).state = value;
              ref.read(newsFeedProvider.notifier)
                  .loadInitial(category: value == 'all' ? null : value);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: isActive
                    ? AppColors.ashokaMaroon
                    : isDark
                        ? const Color(0xFF2D1515)
                        : const Color(0xFFFFF3E0),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: isActive
                      ? AppColors.ashokaMaroon
                      : AppColors.ashokaRed.withOpacity(0.2),
                ),
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: isActive
                      ? Colors.white
                      : isDark
                          ? AppColors.ashokaRedLight
                          : AppColors.ashokaMaroon,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
