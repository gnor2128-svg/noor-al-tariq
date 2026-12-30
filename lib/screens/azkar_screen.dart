import 'package:material_ui/material_ui.dart';

import '../models/dhikr_item.dart';
import '../models/quran_models.dart';
import '../theme/app_theme.dart';
import 'azkar_detail_screen.dart';

/// شاشة تصنيفات أذكار المسلم مع نسبة الإنجاز لكل تصنيف.
class AzkarScreen extends StatelessWidget {
  const AzkarScreen({
    super.key,
    required this.categories,
    required this.completedIds,
    required this.quranFontSize,
    required this.onDhikrCompleted,
  });

  final List<AzkarCategory> categories;
  final Set<String> completedIds;
  final double quranFontSize;
  final ValueChanged<String> onDhikrCompleted;

  IconData _categoryIcon(String id) {
    switch (id) {
      case 'morning':
        return Icons.wb_sunny_outlined;
      case 'evening':
        return Icons.nights_stay_outlined;
      case 'after-prayer':
        return Icons.mosque_outlined;
      case 'sleep':
        return Icons.bedtime_outlined;
      default:
        return Icons.auto_awesome_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 110),
      children: [
        Text(
          'أذكار المسلم',
          style: AppTheme.uiTextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppColors.emerald,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'اضغط على أي تصنيف لفتح الأذكار مع عدّاد التكرار',
          style: AppTheme.uiTextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 20),
        for (final category in categories) ...[
          _CategoryCard(
            category: category,
            icon: _categoryIcon(category.id),
            completedCount: category.items
                .where((item) => completedIds.contains(item.id))
                .length,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => Directionality(
                    textDirection: TextDirection.rtl,
                    child: AzkarDetailScreen(
                      category: category,
                      initialCompletedIds: completedIds,
                      quranFontSize: quranFontSize,
                      onDhikrCompleted: onDhikrCompleted,
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.icon,
    required this.completedCount,
    required this.onTap,
  });

  final AzkarCategory category;
  final IconData icon;
  final int completedCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final total = category.items.length;
    final progress = total == 0 ? 0.0 : completedCount / total;
    final isAllDone = total > 0 && completedCount == total;

    return Material(
      color: AppColors.cardSurface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isAllDone
                  ? AppColors.emerald.withValues(alpha: 0.45)
                  : AppColors.cardBorder,
            ),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.emeraldSecondaryBg,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(icon, color: AppColors.emerald, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          category.title,
                          style: AppTheme.uiTextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          category.subtitle,
                          style: AppTheme.uiTextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (isAllDone)
                    const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.emerald,
                      size: 22,
                    )
                  else
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textMuted,
                      size: 22,
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 5,
                        backgroundColor: AppColors.emeraldSecondaryBg,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.emerald,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '${DhikrItem.toArabicDigits(completedCount)} / ${DhikrItem.toArabicDigits(total)}',
                    style: AppTheme.uiTextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
