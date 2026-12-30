import 'package:material_ui/material_ui.dart';

import '../models/dhikr_item.dart';
import '../models/quran_preferences.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';

/// شاشة الإعدادات والمزيد (حجم الخط، التلاوة والتفسير، التنبيهات المحلية، إحصائيات القراءة).
class MoreScreen extends StatelessWidget {
  const MoreScreen({
    super.key,
    required this.quranFontSize,
    required this.onFontSizeChanged,
    required this.dailyRemindersEnabled,
    required this.onRemindersToggled,
    required this.silentNotifications,
    required this.onSilentNotificationsToggled,
    required this.schedules,
    required this.onScheduleToggled,
    required this.onScheduleTimeChanged,
    required this.onTestNotification,
    required this.autoAdvanceEnabled,
    required this.onAutoAdvanceToggled,
    required this.reciterId,
    required this.onReciterChanged,
    required this.playbackMode,
    required this.onPlaybackModeChanged,
    required this.tafsirEditionId,
    required this.onTafsirEditionChanged,
    required this.completedCount,
    required this.onResetProgress,
  });

  final double quranFontSize;
  final ValueChanged<double> onFontSizeChanged;
  final bool dailyRemindersEnabled;
  final ValueChanged<bool> onRemindersToggled;
  final bool silentNotifications;
  final ValueChanged<bool> onSilentNotificationsToggled;
  final List<ReminderSchedule> schedules;
  final void Function(int id, bool enabled) onScheduleToggled;
  final void Function(int id, TimeOfDay time) onScheduleTimeChanged;
  final VoidCallback onTestNotification;
  final bool autoAdvanceEnabled;
  final ValueChanged<bool> onAutoAdvanceToggled;
  final String reciterId;
  final ValueChanged<String> onReciterChanged;
  final PlaybackMode playbackMode;
  final ValueChanged<PlaybackMode> onPlaybackModeChanged;
  final String tafsirEditionId;
  final ValueChanged<String> onTafsirEditionChanged;
  final int completedCount;
  final VoidCallback onResetProgress;

  Future<void> _pickTime(
    BuildContext context,
    ReminderSchedule schedule,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: schedule.time,
      helpText: 'اختر وقت ${schedule.title}',
      cancelText: 'إلغاء',
      confirmText: 'حفظ',
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.dark(
                primary: AppColors.emerald,
                onPrimary: AppColors.emeraldDarkText,
                surface: AppColors.cardSurface,
                onSurface: AppColors.textPrimary,
              ),
            ),
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
    );

    if (picked != null) {
      onScheduleTimeChanged(schedule.id, picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 110),
      children: [
        Text(
          'المزيد',
          style: AppTheme.uiTextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppColors.emerald,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'إعدادات الخط والتنبيهات وإحصائيات القراءة',
          style: AppTheme.uiTextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w400,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 20),

        // بطاقة ملخص القراءة
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.cardSurface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: AppColors.emeraldSecondaryBg,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  color: AppColors.emerald,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'إجمالي المقروء',
                      style: AppTheme.uiTextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      '${DhikrItem.toArabicDigits(completedCount)} آية / ذكر',
                      style: AppTheme.uiTextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              if (completedCount > 0)
                TextButton(
                  onPressed: onResetProgress,
                  child: Text(
                    'إعادة ضبط',
                    style: AppTheme.uiTextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // إعدادات التنبيهات المحلية للأذكار
        Container(
          decoration: BoxDecoration(
            color: AppColors.cardSurface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            children: [
              _SettingSwitchTile(
                icon: Icons.notifications_active_outlined,
                title: 'التنبيهات المحلية للأذكار',
                subtitle: 'تذكير يومي بمواعيد الأذكار والورد القرآني',
                value: dailyRemindersEnabled,
                onChanged: onRemindersToggled,
              ),
              if (dailyRemindersEnabled) ...[
                const Divider(
                  height: 1,
                  indent: 16,
                  endIndent: 16,
                  color: AppColors.cardBorder,
                ),
                _SettingSwitchTile(
                  icon: Icons.volume_off_outlined,
                  title: 'إشعارات صامتة',
                  subtitle: silentNotifications
                      ? 'صمت كامل بدون نغمة تنبيه'
                      : 'نغمة تنبيه هادئة',
                  value: silentNotifications,
                  onChanged: onSilentNotificationsToggled,
                ),
                const Divider(
                  height: 1,
                  indent: 16,
                  endIndent: 16,
                  color: AppColors.cardBorder,
                ),
                for (final schedule in schedules) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                schedule.title,
                                style: AppTheme.uiTextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: schedule.enabled
                                      ? AppColors.textPrimary
                                      : AppColors.textMuted,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                schedule.body,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.uiTextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        // زر اختيار وقت التنبيه
                        InkWell(
                          onTap: () => _pickTime(context, schedule),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.emeraldSecondaryBg,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppColors.emerald.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Text(
                              schedule.formattedTime,
                              style: AppTheme.uiTextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.emerald,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Switch(
                          value: schedule.enabled,
                          onChanged: (value) =>
                              onScheduleToggled(schedule.id, value),
                          activeThumbColor: AppColors.emerald,
                          activeTrackColor: AppColors.emeraldSecondaryBg,
                        ),
                      ],
                    ),
                  ),
                ],
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
                  child: SizedBox(
                    width: double.infinity,
                    height: 42,
                    child: OutlinedButton.icon(
                      onPressed: onTestNotification,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.emerald,
                        side: BorderSide(
                          color: AppColors.emerald.withValues(alpha: 0.45),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(
                        Icons.notifications_none_rounded,
                        size: 18,
                      ),
                      label: Text(
                        'إرسال تنبيه تجريبي الآن',
                        style: AppTheme.uiTextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.emerald,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // إعداد حجم الخط القرآني مع معاينة مباشرة
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.cardSurface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'حجم خط الآيات والأذكار',
                    style: AppTheme.uiTextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    DhikrItem.toArabicDigits(quranFontSize.round()),
                    style: AppTheme.uiTextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.emerald,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.background.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                  textAlign: TextAlign.center,
                  style: AppTheme.quranTextStyle(fontSize: quranFontSize),
                ),
              ),
              const SizedBox(height: 8),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: AppColors.emerald,
                  inactiveTrackColor: AppColors.emeraldSecondaryBg,
                  thumbColor: AppColors.emerald,
                  overlayColor: AppColors.emerald.withValues(alpha: 0.16),
                ),
                child: Slider(
                  min: 20,
                  max: 34,
                  divisions: 7,
                  value: quranFontSize,
                  onChanged: onFontSizeChanged,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // إعدادات التلاوة والتفسير
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.cardSurface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'التلاوة والتفسير',
                style: AppTheme.uiTextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.emerald,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'القارئ',
                style: AppTheme.uiTextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: ReciterInfo.byId(reciterId).id,
                dropdownColor: AppColors.cardSurface,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppColors.background,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.cardBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.cardBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.emerald),
                  ),
                ),
                items: [
                  for (final reciter in ReciterInfo.all)
                    DropdownMenuItem<String>(
                      value: reciter.id,
                      child: Text(
                        reciter.name,
                        style: AppTheme.uiTextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) onReciterChanged(value);
                },
              ),
              const SizedBox(height: 16),
              Text(
                'وضع التشغيل الصوتي',
                style: AppTheme.uiTextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final mode in PlaybackMode.values)
                    ChoiceChip(
                      label: Text(
                        mode.label,
                        style: AppTheme.uiTextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: playbackMode == mode
                              ? AppColors.emeraldDarkText
                              : AppColors.textSecondary,
                        ),
                      ),
                      selected: playbackMode == mode,
                      selectedColor: AppColors.emerald,
                      backgroundColor: AppColors.background,
                      side: BorderSide(
                        color: playbackMode == mode
                            ? AppColors.emerald
                            : AppColors.cardBorder,
                      ),
                      showCheckmark: false,
                      onSelected: (_) => onPlaybackModeChanged(mode),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'مصدر التفسير الافتراضي',
                style: AppTheme.uiTextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final edition in TafsirEdition.all)
                    ChoiceChip(
                      label: Text(
                        edition.name,
                        style: AppTheme.uiTextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: tafsirEditionId == edition.id
                              ? AppColors.emeraldDarkText
                              : AppColors.textSecondary,
                        ),
                      ),
                      selected: tafsirEditionId == edition.id,
                      selectedColor: AppColors.emerald,
                      backgroundColor: AppColors.background,
                      side: BorderSide(
                        color: tafsirEditionId == edition.id
                            ? AppColors.emerald
                            : AppColors.cardBorder,
                      ),
                      showCheckmark: false,
                      onSelected: (_) => onTafsirEditionChanged(edition.id),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // خيار الانتقال التلقائي
        Container(
          decoration: BoxDecoration(
            color: AppColors.cardSurface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: _SettingSwitchTile(
            icon: Icons.skip_next_rounded,
            title: 'الانتقال التلقائي بعد الإتمام',
            subtitle: 'الانتقال للآية التالية عند الضغط على "تم"',
            value: autoAdvanceEnabled,
            onChanged: onAutoAdvanceToggled,
          ),
        ),
        const SizedBox(height: 16),

        // عن التطبيق
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.cardSurface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'عن تطبيق نور الطريق',
                style: AppTheme.uiTextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.emerald,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'تطبيق إسلامي خفيف لعرض الأذكار والآيات القرآنية بواجهة داكنة مريحة للعين، مهيأ للتوسع بإضافة باقي السور والأذكار والتنبيهات المحلية.',
                style: AppTheme.uiTextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textSecondary,
                  height: 1.7,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'الإصدار ١.٠.٠',
                style: AppTheme.uiTextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SettingSwitchTile extends StatelessWidget {
  const _SettingSwitchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      value: value,
      onChanged: onChanged,
      activeThumbColor: AppColors.emerald,
      activeTrackColor: AppColors.emeraldSecondaryBg,
      secondary: Icon(icon, color: AppColors.emerald),
      title: Text(
        title,
        style: AppTheme.uiTextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: AppTheme.uiTextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
