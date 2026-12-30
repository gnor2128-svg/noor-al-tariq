/// نوع المحتوى لتمييز الآيات القرآنية عن الأذكار العامة،
/// مما يسهّل التوسع لاحقاً بإضافة باقي السور والأذكار.
enum ContentType { quran, dhikr }

/// نموذج بيانات موحّد للآية القرآنية أو الذكر.
class DhikrItem {
  const DhikrItem({
    required this.id,
    required this.type,
    required this.title,
    required this.text,
    required this.tafsir,
    this.ayahNumber,
    this.source,
    this.audioUrl,
    this.repeatCount = 1,
  });

  final String id;
  final ContentType type;

  /// اسم السورة (للآيات) أو عنوان الذكر (للأذكار).
  final String title;

  /// النص القرآني أو نص الذكر.
  final String text;

  /// التفسير (للآيات) أو فضل/شرح الذكر.
  final String tafsir;

  /// رقم الآية (اختياري، يُستخدم للآيات القرآنية).
  final int? ayahNumber;

  /// مصدر التفسير أو الحديث (مثال: التفسير الميسر).
  final String? source;

  /// رابط التلاوة الصوتية (اختياري).
  final String? audioUrl;

  /// عدد مرات التكرار المطلوبة للذكر (افتراضياً 1).
  final int repeatCount;

  /// تحويل الأرقام الإنجليزية إلى أرقام عربية مشرقية (١٢٣).
  static String toArabicDigits(int number) {
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    var result = number.toString();
    for (var i = 0; i < english.length; i++) {
      result = result.replaceAll(english[i], arabic[i]);
    }
    return result;
  }

  /// العنوان المنسّق أعلى البطاقة، مثل: "سورة آل عمران: ١٨٩".
  String get formattedHeader {
    if (type == ContentType.quran && ayahNumber != null) {
      return '$title: ${toArabicDigits(ayahNumber!)}';
    }
    return title;
  }

  /// رقم الآية بالأرقام العربية داخل رمز مزخرف في نهاية النص.
  String? get formattedAyahMarker {
    if (type == ContentType.quran && ayahNumber != null) {
      return '\u06DD${toArabicDigits(ayahNumber!)}';
    }
    return null;
  }

  /// نص جاهز للمشاركة أو النسخ.
  String toShareText() {
    final buffer = StringBuffer()..writeln(formattedHeader)..writeln();
    if (type == ContentType.quran && ayahNumber != null) {
      buffer.writeln('﴿$text﴾');
    } else {
      buffer.writeln(text);
    }
    if (source != null && source!.isNotEmpty) {
      buffer
        ..writeln()
        ..write('— $source');
    }
    return buffer.toString();
  }
}
