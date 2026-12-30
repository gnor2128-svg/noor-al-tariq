import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../models/dhikr_item.dart';
import '../models/quran_models.dart';
import '../theme/app_theme.dart';
import '../widgets/tafsir_bottom_sheet.dart';

/// شاشة تفاصيل تصنيف الأذكار مع عدّاد تسبيح تفاعلي لكل ذكر.
class AzkarDetailScreen extends StatefulWidget {
  const AzkarDetailScreen({
    super.key,
    required this.category,
    required this.initialCompletedIds,
    required this.quranFontSize,
    required this.onDhikrCompleted,
  });

  final AzkarCategory category;
  final Set<String> initialCompletedIds;
  final double quranFontSize;
  final ValueChanged<String> onDhikrCompleted;

  @override
  State<AzkarDetailScreen> createState() => _AzkarDetailScreenState();
}

class _AzkarDetailScreenState extends State<AzkarDetailScreen> {
  final Map<String, int> _remainingCounts = {};
  late final Set<String> _completedIds;

  @override
  void initState() {
    super.initState();
    _completedIds = Set<String>.from(widget.initialCompletedIds);
    for (final item in widget.category.items) {
      _remainingCounts[item.id] =
          _completedIds.contains(item.id) ? 0 : item.repeatCount;
    }
  }

  void _decrement(DhikrItem item) {
    final current = _remainingCounts[item.id] ?? item.repeatCount;
    if (current <= 0) return;

    HapticFeedback.selectionClick();
    final next = current - 1;
    setState(() {
      _remainingCounts[item.id] = next;
      if (next == 0) {
        _completedIds.add(item.id);
        widget.onDhikrCompleted(item.id);
      }
    });
  }

  void _resetItem(DhikrItem item) {
    setState(() {
      _remainingCounts[item.id] = item.repeatCount;
      _completedIds.remove(item.id);
    });
  }

  Future<void> _share(DhikrItem item) async {
    final text = item.toShareText();
    await Clipboard.setData(ClipboardData(text: text));
    try {
      await SharePlus.instance.share(ShareParams(text: text));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('تم نسخ الذكر إلى الحافظة')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.category.items;
    final doneCount =
        items.where((item) => (_remainingCounts[item.id] ?? 0) == 0).length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        title: Text(
          widget.category.title,
          style: AppTheme.uiTextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.emerald,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 16),
            child: Center(
              child: Text(
                '${DhikrItem.toArabicDigits(doneCount)}/${DhikrItem.toArabicDigits(items.length)}',
                style: AppTheme.uiTextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 14),
        itemBuilder: (context, index) {
          final item = items[index];
          final remaining = _remainingCounts[item.id] ?? item.repeatCount;
          final isDone = remaining == 0;

          return Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.cardSurface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isDone
                    ? AppColors.emerald.withValues(alpha: 0.45)
                    : AppColors.cardBorder,
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      item.source ?? widget.category.title,
                      style: AppTheme.uiTextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.emerald,
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'الشرح',
                          onPressed: () => TafsirBottomSheet.show(context, item),
                          icon: const Icon(
                            Icons.info_outline_rounded,
                            size: 20,
                            color: AppColors.textSecondary,
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                        IconButton(
                          tooltip: 'مشاركة',
                          onPressed: () => _share(item),
                          icon: const Icon(
                            Icons.share_outlined,
                            size: 19,
                            color: AppColors.textSecondary,
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  item.text,
                  textAlign: TextAlign.center,
                  style: AppTheme.quranTextStyle(
                    fontSize: (widget.quranFontSize - 4).clamp(18, 28),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 46,
                        child: ElevatedButton(
                          onPressed: isDone ? null : () => _decrement(item),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.emerald,
                            disabledBackgroundColor:
                                AppColors.emeraldSecondaryBg,
                            foregroundColor: AppColors.emeraldDarkText,
                            disabledForegroundColor: AppColors.emerald,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            isDone
                                ? 'تم بحمد الله ✓'
                                : 'المتبقي: ${DhikrItem.toArabicDigits(remaining)}',
                            style: AppTheme.uiTextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: isDone
                                  ? AppColors.emerald
                                  : AppColors.emeraldDarkText,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (isDone) ...[
                      const SizedBox(width: 10),
                      SizedBox(
                        height: 46,
                        child: TextButton(
                          onPressed: () => _resetItem(item),
                          style: TextButton.styleFrom(
                            backgroundColor: AppColors.background,
                            foregroundColor: AppColors.textSecondary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side:
                                  const BorderSide(color: AppColors.cardBorder),
                            ),
                          ),
                          child: const Icon(Icons.refresh_rounded, size: 20),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
