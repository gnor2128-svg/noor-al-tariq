import 'package:material_ui/material_ui.dart';

import '../models/dhikr_item.dart';
import '../theme/app_theme.dart';

/// البطاقة العائمة الرئيسية لعرض الآية أو الذكر مع أزرار التنقل والتحكم.
class DhikrModalCard extends StatelessWidget {
  const DhikrModalCard({
    super.key,
    required this.item,
    required this.hasPrevious,
    required this.hasNext,
    required this.isPlaying,
    required this.isLoadingAudio,
    required this.onPrevious,
    required this.onNext,
    required this.onPlayToggle,
    required this.onTafsir,
    required this.onDone,
    required this.onShare,
    this.isBookmarked = false,
    this.onBookmarkToggle,
    this.fontSize = 27,
  });

  final DhikrItem item;
  final bool hasPrevious;
  final bool hasNext;
  final bool isPlaying;
  final bool isLoadingAudio;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onPlayToggle;
  final VoidCallback onTafsir;
  final VoidCallback onDone;
  final VoidCallback onShare;
  final bool isBookmarked;
  final VoidCallback? onBookmarkToggle;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.cardBorder, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.55),
            blurRadius: 28,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // العنوان الأخضر وأيقونة المشاركة وأيقونة الحفظ
          _buildHeader(),
          const SizedBox(height: 28),

          // النص القرآني أو الذكر في المنتصف
          _buildBodyText(),
          const SizedBox(height: 30),

          // أزرار التنقل: السابق / التالي
          _buildNavigationRow(),
          const SizedBox(height: 20),

          // أزرار التحكم: تشغيل صوتي، التفسير، تم
          _buildActionsRow(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: 36,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (onBookmarkToggle != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: IconButton(
                onPressed: onBookmarkToggle,
                tooltip: isBookmarked ? 'إزالة علامة التوقف' : 'حفظ موضع التوقف',
                style: IconButton.styleFrom(
                  foregroundColor: isBookmarked
                      ? AppColors.emerald
                      : AppColors.textSecondary,
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(36, 36),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: Icon(
                  isBookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  size: 21,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              item.formattedHeader,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTheme.uiTextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.emerald,
              ),
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: IconButton(
              onPressed: onShare,
              tooltip: 'مشاركة',
              style: IconButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
                padding: EdgeInsets.zero,
                minimumSize: const Size(36, 36),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: const Icon(Icons.share_outlined, size: 21),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBodyText() {
    final isQuran = item.type == ContentType.quran && item.ayahNumber != null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        child: RichText(
          key: ValueKey(item.id),
          textAlign: TextAlign.center,
          textDirection: TextDirection.rtl,
          text: TextSpan(
            style: AppTheme.quranTextStyle(fontSize: fontSize),
            children: [
              TextSpan(text: item.text),
              if (isQuran) ...[
                const TextSpan(text: '  '),
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: _AyahNumberBadge(
                    number: DhikrItem.toArabicDigits(item.ayahNumber!),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavigationRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // يمين (في اتجاه RTL): السابق مع سهم لليمين
          _NavTextButton(
            label: 'السابق',
            icon: Icons.arrow_back_rounded,
            iconAtStart: true,
            enabled: hasPrevious,
            onTap: onPrevious,
          ),
          // يسار (في اتجاه RTL): التالي مع سهم لليسار
          _NavTextButton(
            label: 'التالي',
            icon: Icons.arrow_forward_rounded,
            iconAtStart: false,
            enabled: hasNext,
            onTap: onNext,
          ),
        ],
      ),
    );
  }

  Widget _buildActionsRow() {
    return Row(
      children: [
        // زر التشغيل الصوتي الدائري (يمين في اتجاه RTL)
        Material(
          color: AppColors.emerald,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onPlayToggle,
            customBorder: const CircleBorder(),
            child: SizedBox(
              width: 44,
              height: 44,
              child: Center(
                child: isLoadingAudio
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: AppColors.emeraldDarkText,
                        ),
                      )
                    : Icon(
                        isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        size: 26,
                        color: AppColors.emeraldDarkText,
                      ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 14),

        // زر التفسير الثانوي (المنتصف)
        Expanded(
          child: SizedBox(
            height: 48,
            child: TextButton(
              onPressed: onTafsir,
              style: TextButton.styleFrom(
                backgroundColor: AppColors.emeraldSecondaryBg,
                foregroundColor: AppColors.emerald,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                item.type == ContentType.quran ? 'التفسير' : 'الشرح',
                style: AppTheme.uiTextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.emerald,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),

        // زر تم الأساسي (يسار في اتجاه RTL)
        Expanded(
          child: SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: onDone,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.emerald,
                foregroundColor: AppColors.emeraldDarkText,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                'تم',
                style: AppTheme.uiTextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.emeraldDarkText,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// زر نصي للتنقل بين الآيات والأذكار.
class _NavTextButton extends StatelessWidget {
  const _NavTextButton({
    required this.label,
    required this.icon,
    required this.iconAtStart,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool iconAtStart;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = enabled ? AppColors.textPrimary : AppColors.textMuted;

    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (iconAtStart) ...[
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: AppTheme.uiTextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
            if (!iconAtStart) ...[
              const SizedBox(width: 6),
              Icon(icon, size: 18, color: color),
            ],
          ],
        ),
      ),
    );
  }
}

/// زخرفة بسيطة ومرتبة لعرض رقم الآية في نهاية النص.
class _AyahNumberBadge extends StatelessWidget {
  const _AyahNumberBadge({required this.number});

  final String number;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.textSecondary, width: 1.2),
      ),
      child: Container(
        width: 24,
        height: 24,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.textSecondary.withValues(alpha: 0.45),
            width: 0.8,
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: Text(
              number,
              style: AppTheme.uiTextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
