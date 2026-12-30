import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../models/quran_models.dart';
import '../theme/app_theme.dart';

/// شاشة رسائل التذكير اليومية (رسائل أذكاري).
class MessagesScreen extends StatelessWidget {
  const MessagesScreen({
    super.key,
    required this.messages,
    required this.onMarkRead,
    required this.onMarkAllRead,
  });

  final List<DailyMessage> messages;
  final ValueChanged<String> onMarkRead;
  final VoidCallback onMarkAllRead;

  Future<void> _shareMessage(BuildContext context, DailyMessage message) async {
    final text = '${message.title}\n\n${message.body}\n\n— ${message.source}';
    await Clipboard.setData(ClipboardData(text: text));
    try {
      await SharePlus.instance.share(ShareParams(text: text));
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text('تم نسخ الرسالة إلى الحافظة')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = messages.where((m) => m.isUnread).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 110),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'رسائل أذكاري',
                    style: AppTheme.uiTextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.emerald,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    unreadCount > 0
                        ? 'لديك $unreadCount رسائل غير مقروءة'
                        : 'جميع الرسائل مقروءة',
                    style: AppTheme.uiTextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            if (unreadCount > 0)
              TextButton(
                onPressed: onMarkAllRead,
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.emeraldSecondaryBg,
                  foregroundColor: AppColors.emerald,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'تحديد الكل كمقروء',
                  style: AppTheme.uiTextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.emerald,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        for (final message in messages) ...[
          Material(
            color: AppColors.cardSurface,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => onMarkRead(message.id),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: message.isUnread
                        ? AppColors.emerald.withValues(alpha: 0.45)
                        : AppColors.cardBorder,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (message.isUnread) ...[
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.notificationDot,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Expanded(
                          child: Text(
                            message.title,
                            style: AppTheme.uiTextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.emerald,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => _shareMessage(context, message),
                          tooltip: 'مشاركة',
                          icon: const Icon(
                            Icons.share_outlined,
                            size: 19,
                            color: AppColors.textSecondary,
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      message.body,
                      style: AppTheme.uiTextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textPrimary,
                        height: 1.75,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          message.source,
                          style: AppTheme.uiTextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textMuted,
                          ),
                        ),
                        Text(
                          message.timeLabel,
                          style: AppTheme.uiTextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}
