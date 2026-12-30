import 'dart:convert';
import 'dart:io';

import '../services/notification_service.dart';

/// نموذج حفظ موضع التوقف (Bookmark) للعودة السريعة إلى آخر آية/ذكر.
class BookmarkData {
  const BookmarkData({
    required this.itemId,
    required this.title,
    required this.surahOrGroupKey,
    required this.index,
  });

  final String itemId;
  final String title;
  final String surahOrGroupKey;
  final int index;

  Map<String, dynamic> toJson() => {
        'itemId': itemId,
        'title': title,
        'surahOrGroupKey': surahOrGroupKey,
        'index': index,
      };

  static BookmarkData? fromJson(dynamic raw) {
    if (raw is! Map<String, dynamic>) return null;
    final itemId = raw['itemId'];
    final title = raw['title'];
    final key = raw['surahOrGroupKey'];
    final index = raw['index'];
    if (itemId is String && title is String && key is String && index is int) {
      return BookmarkData(
        itemId: itemId,
        title: title,
        surahOrGroupKey: key,
        index: index,
      );
    }
    return null;
  }
}

/// حالة التطبيق المحفوظة محلياً (الإعدادات، التقدم، التنبيهات، وموضع التوقف).
class AppPersistedState {
  const AppPersistedState({
    required this.completedIds,
    required this.quranFontSize,
    required this.dailyRemindersEnabled,
    required this.autoAdvanceEnabled,
    required this.reminderSchedules,
    this.bookmark,
    this.silentNotifications = false,
    this.reciterId = 'alafasy',
    this.playbackMode = 'single',
    this.tafsirEditionId = 'ar.muyassar',
  });

  final Set<String> completedIds;
  final double quranFontSize;
  final bool dailyRemindersEnabled;
  final bool autoAdvanceEnabled;
  final List<ReminderSchedule> reminderSchedules;
  final BookmarkData? bookmark;
  final bool silentNotifications;
  final String reciterId;
  final String playbackMode;
  final String tafsirEditionId;

  Map<String, dynamic> toJson() => {
        'completedIds': completedIds.toList(),
        'quranFontSize': quranFontSize,
        'dailyRemindersEnabled': dailyRemindersEnabled,
        'autoAdvanceEnabled': autoAdvanceEnabled,
        'silentNotifications': silentNotifications,
        'reciterId': reciterId,
        'playbackMode': playbackMode,
        'tafsirEditionId': tafsirEditionId,
        'bookmark': bookmark?.toJson(),
        'reminderSchedules': reminderSchedules
            .map(
              (s) => {
                'id': s.id,
                'title': s.title,
                'body': s.body,
                'hour': s.hour,
                'minute': s.minute,
                'enabled': s.enabled,
              },
            )
            .toList(),
      };

  factory AppPersistedState.fromJson(Map<String, dynamic> json) {
    final completedRaw = json['completedIds'];
    final completedIds = completedRaw is List
        ? completedRaw.whereType<String>().toSet()
        : <String>{};

    final schedulesRaw = json['reminderSchedules'];
    final schedules = <ReminderSchedule>[];
    if (schedulesRaw is List) {
      for (final item in schedulesRaw) {
        if (item is Map<String, dynamic> &&
            item['id'] is int &&
            item['title'] is String &&
            item['body'] is String &&
            item['hour'] is int &&
            item['minute'] is int) {
          schedules.add(
            ReminderSchedule(
              id: item['id'] as int,
              title: item['title'] as String,
              body: item['body'] as String,
              hour: item['hour'] as int,
              minute: item['minute'] as int,
              enabled: item['enabled'] is bool ? item['enabled'] as bool : true,
            ),
          );
        }
      }
    }

    return AppPersistedState(
      completedIds: completedIds,
      quranFontSize: (json['quranFontSize'] is num)
          ? (json['quranFontSize'] as num).toDouble().clamp(20, 34)
          : 27,
      dailyRemindersEnabled: json['dailyRemindersEnabled'] is bool
          ? json['dailyRemindersEnabled'] as bool
          : true,
      autoAdvanceEnabled: json['autoAdvanceEnabled'] is bool
          ? json['autoAdvanceEnabled'] as bool
          : false,
      silentNotifications: json['silentNotifications'] is bool
          ? json['silentNotifications'] as bool
          : false,
      reciterId: json['reciterId'] is String
          ? json['reciterId'] as String
          : 'alafasy',
      playbackMode: json['playbackMode'] is String
          ? json['playbackMode'] as String
          : 'single',
      tafsirEditionId: json['tafsirEditionId'] is String
          ? json['tafsirEditionId'] as String
          : 'ar.muyassar',
      bookmark: BookmarkData.fromJson(json['bookmark']),
      reminderSchedules: schedules.isNotEmpty
          ? schedules
          : List.of(NotificationService.defaultSchedules),
    );
  }
}

/// خدمة حفظ محلي بسيطة بصيغة JSON بدون حزم إضافية خارجية.
///
/// ملاحظة: على بيئات الجوال يمكن استبدال مسار الملف بـ `getApplicationDocumentsDirectory()`
/// من حزمة `path_provider` عند إضافتها مباشرة إلى `pubspec.yaml`.
class LocalStorageService {
  LocalStorageService._();

  static final LocalStorageService instance = LocalStorageService._();

  static const String _fileName = 'athkari_state.json';

  File _getStateFile() {
    final baseDir = Directory('${Directory.systemTemp.path}/athkari_app');
    if (!baseDir.existsSync()) {
      baseDir.createSync(recursive: true);
    }
    return File('${baseDir.path}/$_fileName');
  }

  /// تحميل الحالة المحفوظة، أو إرجاع `null` عند أول تشغيل أو تعذر القراءة.
  Future<AppPersistedState?> loadState() async {
    try {
      final file = _getStateFile();
      if (!await file.exists()) return null;
      final content = await file.readAsString();
      if (content.trim().isEmpty) return null;
      final decoded = jsonDecode(content);
      if (decoded is! Map<String, dynamic>) return null;
      return AppPersistedState.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  /// حفظ الحالة الحالية في ملف JSON محلي.
  Future<void> saveState(AppPersistedState state) async {
    try {
      final file = _getStateFile();
      await file.writeAsString(jsonEncode(state.toJson()), flush: true);
    } catch (_) {
      // نتجاهل أخطاء الكتابة غير الحرجة حتى لا يتعطل استخدام التطبيق.
    }
  }
}
