import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// نموذج عنصر في شريط التنقل السفلي.
class _NavTabItem {
  const _NavTabItem({
    required this.label,
    this.faIcon,
    this.hasBadge = false,
  });

  final String label;
  final FaIconData? faIcon;
  final bool hasBadge;
}

/// شريط التنقل السفلي الدائري الداكن المكون من 5 أقسام رئيسية.
class FloatingBottomNavBar extends StatelessWidget {
  const FloatingBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.showMessagesBadge = true,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool showMessagesBadge;

  List<_NavTabItem> get _items => [
        const _NavTabItem(
          label: 'أذكاري',
          faIcon: FontAwesomeIcons.house,
        ),
        _NavTabItem(
          label: 'رسائل أذكاري',
          faIcon: FontAwesomeIcons.bell,
          hasBadge: showMessagesBadge,
        ),
        const _NavTabItem(
          label: 'قرآن',
          faIcon: FontAwesomeIcons.bookOpen,
        ),
        const _NavTabItem(
          label: 'أذكار المسلم',
          faIcon: FontAwesomeIcons.handsPraying,
        ),
        const _NavTabItem(
          label: 'المزيد',
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.navBarBackground,
        borderRadius: BorderRadius.circular(42),
        border: Border.all(color: AppColors.navBarBorder, width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(_items.length, (index) {
          final item = _items[index];
          final isActive = index == currentIndex;

          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onTap(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.navActiveBackground
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(36),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        if (item.faIcon == null)
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isActive
                                    ? AppColors.emerald
                                    : AppColors.textSecondary,
                                width: 1.5,
                              ),
                            ),
                            child: Icon(
                              Icons.more_horiz_rounded,
                              size: 14,
                              color: isActive
                                  ? AppColors.emerald
                                  : AppColors.textSecondary,
                            ),
                          )
                        else
                          FaIcon(
                            item.faIcon!,
                            size: 20,
                            color: isActive
                                ? AppColors.emerald
                                : AppColors.textSecondary,
                          ),
                        if (item.hasBadge)
                          Positioned(
                            top: -2,
                            right: -3,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.notificationDot,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        item.label,
                        maxLines: 1,
                        style: AppTheme.uiTextStyle(
                          fontSize: 11,
                          fontWeight:
                              isActive ? FontWeight.w700 : FontWeight.w500,
                          color: isActive
                              ? AppColors.emerald
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
