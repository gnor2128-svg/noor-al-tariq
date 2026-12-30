import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/dhikr_item.dart';

/// نموذج جدولة تنبيه يومي متكرر لأحد الأذكار أو الورد القرآني.
class ReminderSchedule {
  const ReminderSchedule({
    required this.id,
    required this.title,
    required this.body,
    required this.hour,
    required this.minute,
    this.enabled = true,
  });

  final int id;
  final String title;
  final String body;
  final int hour;
  final int minute;
  final bool enabled;

  TimeOfDay get time => TimeOfDay(hour: hour, minute: minute);

  /// تنسيق الوقت بالعربية (مثال: ٦:٠٠ ص أو ٩:٣٠ م).
  String get formattedTime {
    final isPm = hour >= 12;
    final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    final minuteStr = minute.toString().padLeft(2, '0');
    final period = isPm ? 'م' : 'ص';
    final raw = '$displayHour:$minuteStr $period';
    return raw.replaceAllMapped(
      RegExp(r'\d'),
      (match) => DhikrItem.toArabicDigits(int.parse(match.group(0)!)),
    );
  }

  ReminderSchedule copyWith({
    int? hour,
    int? minute,
    bool? enabled,
  }) {
    return ReminderSchedule(
      id: id,
      title: title,
      body: body,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      enabled: enabled ?? this.enabled,
    );
  }
}

/// خدمة التنبيهات المحلية للتذكير اليومي بالأذكار والقرآن.
///
/// تعمل حالياً بجدولة داخل التطبيق باستخدام [Timer] بحيث يمكن تجربتها فوراً
/// بدون أي حزم خارجية.
///
/// لتفعيل التنبيهات في الخلفية على مستوى النظام (Android / iOS) عند توفر الإنترنت:
/// 1) نفّذ:
///    `flutter pub add flutter_local_notifications timezone`
/// 2) أضف صلاحيات Android في `android/app/src/main/AndroidManifest.xml`:
///    - `android.permission.POST_NOTIFICATIONS`
///    - `android.permission.RECEIVE_BOOT_COMPLETED`
///    - `android.permission.SCHEDULE_EXACT_ALARM`
/// 3) اربط الدوال `scheduleDailyReminder` و`cancelReminder` بـ `FlutterLocalNotificationsPlugin.zonedSchedule`.
class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  /// المواعيد الافتراضية للتذكيرات اليومية.
  static const List<ReminderSchedule> defaultSchedules = [
    ReminderSchedule(
      id: 1,
      title: 'أذكار الصباح',
      body: 'حان وقت أذكار الصباح؛ حصنك اليومي وطمأنينة قلبك.',
      hour: 6,
      minute: 0,
      enabled: true,
    ),
    ReminderSchedule(
      id: 2,
      title: 'أذكار المساء',
      body: 'لا تنسَ أذكار المساء لسكينة المساء وحفظ الله.',
      hour: 17,
      minute: 0,
      enabled: true,
    ),
    ReminderSchedule(
      id: 3,
      title: 'وِرد القرآن اليومي',
      body: 'خصّص دقائق هادئة لقراءة وِردك اليومي من القرآن الكريم.',
      hour: 21,
      minute: 0,
      enabled: true,
    ),
    ReminderSchedule(
      id: 4,
      title: 'أذكار النوم',
      body: 'اختم يومك بأذكار النوم والاستغفار.',
      hour: 22,
      minute: 30,
      enabled: false,
    ),
  ];

  final Map<int, Timer> _activeTimers = {};
  void Function(ReminderSchedule schedule)? onReminderTriggered;

  /// تهيئة الخدمة (واستبدالها لاحقاً بتهيئة `FlutterLocalNotificationsPlugin`).
  Future<void> initialize({
    void Function(ReminderSchedule schedule)? onTriggered,
  }) async {
    onReminderTriggered = onTriggered;
  }

  /// مزامنة جميع الجداول المفعّلة مع المؤقتات المحلية.
  void syncSchedules({
    required bool masterEnabled,
    required List<ReminderSchedule> schedules,
  }) {
    cancelAll();
    if (!masterEnabled) return;

    for (final schedule in schedules) {
      if (schedule.enabled) {
        scheduleDailyReminder(schedule);
      }
    }
  }

  /// جدولة تنبيه يومي متكرر في الوقت المحدد.
  void scheduleDailyReminder(ReminderSchedule schedule) {
    cancelReminder(schedule.id);

    final delay = _durationUntilNext(schedule.hour, schedule.minute);
    _activeTimers[schedule.id] = Timer(delay, () {
      onReminderTriggered?.call(schedule);
      // إعادة الجدولة لليوم التالي.
      scheduleDailyReminder(schedule);
    });
  }

  /// إرسال تنبيه تجريبي فوري لاختبار العرض والربط مع رسائل أذكاري.
  void triggerTestNotification() {
    onReminderTriggered?.call(
      const ReminderSchedule(
        id: 999,
        title: 'تنبيه تجريبي • أذكاري',
        body: 'تم تفعيل خدمة التنبيهات بنجاح! سيصلك تذكير بالأذكار في مواعيدها.',
        hour: 0,
        minute: 0,
      ),
    );
  }

  /// إلغاء تنبيه محدد.
  void cancelReminder(int id) {
    _activeTimers.remove(id)?.cancel();
  }

  /// إلغاء جميع التنبيهات المجدولة.
  void cancelAll() {
    for (final timer in _activeTimers.values) {
      timer.cancel();
    }
    _activeTimers.clear();
  }

  /// حساب المدة المتبقية حتى الموعد القادم لتنفيذ التنبيه.
  Duration _durationUntilNext(int hour, int minute) {
    final now = DateTime.now();
    var scheduled = DateTime(now.year, now.month, now.day, hour, minute);
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled.difference(now);
  }
}
