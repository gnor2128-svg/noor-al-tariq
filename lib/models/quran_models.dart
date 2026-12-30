import 'dhikr_item.dart';

/// نموذج بيانات السورة القرآنية لتنظيم عرض قائمة السور وآياتها.
class SurahInfo {
  const SurahInfo({
    required this.number,
    required this.name,
    required this.revelationType,
    required this.totalAyahs,
    required this.ayahs,
  });

  final int number;
  final String name;
  final String revelationType; // مكية أو مدنية
  final int totalAyahs;
  final List<DhikrItem> ayahs;
}

/// نموذج تصنيف لأذكار المسلم (الصباح، المساء، النوم، إلخ).
class AzkarCategory {
  const AzkarCategory({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.items,
  });

  final String id;
  final String title;
  final String subtitle;
  final List<DhikrItem> items;
}

/// نموذج رسالة تذكير يومية لقسم "رسائل أذكاري".
class DailyMessage {
  const DailyMessage({
    required this.id,
    required this.title,
    required this.body,
    required this.timeLabel,
    required this.source,
    this.isUnread = false,
  });

  final String id;
  final String title;
  final String body;
  final String timeLabel;
  final String source;
  final bool isUnread;

  DailyMessage copyWith({bool? isUnread}) {
    return DailyMessage(
      id: id,
      title: title,
      body: body,
      timeLabel: timeLabel,
      source: source,
      isUnread: isUnread ?? this.isUnread,
    );
  }
}
