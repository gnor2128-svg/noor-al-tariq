import 'dart:convert';
import 'dart:io';

import '../models/dhikr_item.dart';
import '../models/quran_models.dart';
import '../models/quran_preferences.dart';
import 'all_surahs_metadata.dart';

/// نتيجة البحث داخل نصوص الآيات القرآنية.
class AyahSearchResult {
  const AyahSearchResult({
    required this.surah,
    required this.ayah,
    required this.indexInSurah,
  });

  final SurahInfo surah;
  final DhikrItem ayah;
  final int indexInSurah;
}

/// مستودع القرآن الكريم: يوفّر جميع السور الـ ١١٤ مع تحميل الآيات والتفسير
/// من مصدر موثوق (`api.alquran.cloud`) وتخزينها في الذاكرة وعلى القرص للعمل بدون إنترنت.
class QuranRepository {
  QuranRepository._();

  static final Map<int, List<DhikrItem>> _cache = {};
  static final Map<String, String> _tafsirCache = {};

  /// جميع السور الـ ١١٤ (مرتبة من ١ إلى ١١٤).
  static List<SurahInfo> get allSurahs => AllSurahsMetadata.surahs;

  static Directory _getCacheDir() {
    final dir = Directory('${Directory.systemTemp.path}/athkari_app/surahs');
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    return dir;
  }

  static File _getSurahCacheFile(int surahNumber) {
    return File('${_getCacheDir().path}/surah_$surahNumber.json');
  }

  /// بناء رابط التلاوة الصوتية للآية حسب القارئ المختار.
  static String buildAudioUrl(
    int surahNumber,
    int ayahNumber, {
    String reciterFolder = 'Alafasy_128kbps',
  }) {
    final s = surahNumber.toString().padLeft(3, '0');
    final a = ayahNumber.toString().padLeft(3, '0');
    return 'https://everyayah.com/data/$reciterFolder/$s$a.mp3';
  }

  /// استخراج رقم السورة والآية من عنصر قرآني (إن وُجدا).
  static (int, int)? extractSurahAndAyah(DhikrItem item) {
    final url = item.audioUrl;
    if (url != null) {
      final match = RegExp(r'/(\d{3})(\d{3})\.mp3$').firstMatch(url);
      if (match != null) {
        final s = int.tryParse(match.group(1)!);
        final a = int.tryParse(match.group(2)!);
        if (s != null && a != null) return (s, a);
      }
    }

    final idMatch = RegExp(r'^s(\d+)-a(\d+)$').firstMatch(item.id);
    if (idMatch != null) {
      final s = int.tryParse(idMatch.group(1)!);
      final a = int.tryParse(idMatch.group(2)!);
      if (s != null && a != null) return (s, a);
    }

    return null;
  }

  /// بناء رابط التلاوة الفعلي لعنصر قرآني وفق القارئ المحدد.
  static String? resolveAudioUrl(DhikrItem item, ReciterInfo reciter) {
    final pair = extractSurahAndAyah(item);
    if (pair != null) {
      return buildAudioUrl(pair.$1, pair.$2, reciterFolder: reciter.folder);
    }
    return item.audioUrl;
  }

  /// إزالة التشكيل وتوحيد الألف لتسهيل البحث العربي داخل الآيات.
  static String normalizeArabic(String input) {
    return input
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u06D6-\u06ED]'), '')
        .replaceAll(RegExp(r'[أإآٱ]'), 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ة', 'ه')
        .trim();
  }

  /// البحث داخل نصوص الآيات المحفوظة محلياً أو في الذاكرة.
  static List<AyahSearchResult> searchLoadedAyahs(
    String query, {
    int limit = 25,
  }) {
    final normalizedQuery = normalizeArabic(query);
    if (normalizedQuery.length < 2) return const [];

    final results = <AyahSearchResult>[];
    for (final surah in allSurahs) {
      final ayahs = getLoadedAyahs(surah);
      for (var i = 0; i < ayahs.length; i++) {
        final ayah = ayahs[i];
        if (normalizeArabic(ayah.text).contains(normalizedQuery)) {
          results.add(
            AyahSearchResult(
              surah: surah,
              ayah: ayah,
              indexInSurah: i,
            ),
          );
          if (results.length >= limit) return results;
        }
      }
    }
    return results;
  }

  /// جلب تفسير آية محددة من المصدر المختار مع التخزين المؤقت في الذاكرة.
  static Future<String> fetchTafsirForAyah({
    required int surahNumber,
    required int ayahNumber,
    required TafsirEdition edition,
    required String fallbackTafsir,
  }) async {
    if (edition.id == 'ar.muyassar' && fallbackTafsir.isNotEmpty) {
      return fallbackTafsir;
    }

    final key = '$surahNumber:$ayahNumber:${edition.id}';
    if (_tafsirCache.containsKey(key)) {
      return _tafsirCache[key]!;
    }

    final uri = Uri.parse(
      'https://api.alquran.cloud/v1/ayah/$surahNumber:$ayahNumber/${edition.id}',
    );
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      final request = await client.getUrl(uri);
      final response = await request.close();
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('HTTP ${response.statusCode}');
      }
      final rawBody = await response.transform(utf8.decoder).join();
      final decoded = jsonDecode(rawBody) as Map<String, dynamic>;
      final data = decoded['data'] as Map<String, dynamic>;
      final text = (data['text'] as String).trim();
      if (text.isNotEmpty) {
        _tafsirCache[key] = text;
        return text;
      }
      return fallbackTafsir;
    } finally {
      client.close(force: true);
    }
  }

  /// إرجاع عدد الآيات المحفوظة محلياً/مؤقتاً لسورة معينة.
  static List<DhikrItem> getLoadedAyahs(SurahInfo surah) {
    if (_cache.containsKey(surah.number)) {
      return _cache[surah.number]!;
    }
    return surah.ayahs;
  }

  /// هل تحتوي السورة حالياً على كامل آياتها جاهزة بدون إنترنت؟
  static bool isFullyLoaded(SurahInfo surah) {
    if (_cache.containsKey(surah.number) &&
        _cache[surah.number]!.length >= surah.totalAyahs) {
      return true;
    }
    if (surah.ayahs.length >= surah.totalAyahs && surah.ayahs.isNotEmpty) {
      return true;
    }
    return _getSurahCacheFile(surah.number).existsSync();
  }

  /// قراءة سورة مخزنة محلياً على القرص إن وُجدت.
  static Future<List<DhikrItem>?> _readFromDiskCache(SurahInfo surah) async {
    try {
      final file = _getSurahCacheFile(surah.number);
      if (!await file.exists()) return null;
      final raw = await file.readAsString();
      final list = jsonDecode(raw);
      if (list is! List) return null;

      final items = <DhikrItem>[];
      for (final entry in list) {
        if (entry is Map<String, dynamic> &&
            entry['id'] is String &&
            entry['title'] is String &&
            entry['text'] is String &&
            entry['tafsir'] is String &&
            entry['ayahNumber'] is int) {
          final ayahNum = entry['ayahNumber'] as int;
          items.add(
            DhikrItem(
              id: entry['id'] as String,
              type: ContentType.quran,
              title: entry['title'] as String,
              ayahNumber: ayahNum,
              text: entry['text'] as String,
              tafsir: entry['tafsir'] as String,
              source: entry['source'] as String? ?? 'التفسير الميسر',
              audioUrl: entry['audioUrl'] as String? ??
                  buildAudioUrl(surah.number, ayahNum),
            ),
          );
        }
      }
      if (items.length >= surah.totalAyahs) {
        _cache[surah.number] = items;
        return items;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  /// حفظ آيات السورة محلياً لتعمل لاحقاً بدون اتصال بالإنترنت.
  static Future<void> _saveToDiskCache(
    int surahNumber,
    List<DhikrItem> items,
  ) async {
    try {
      final file = _getSurahCacheFile(surahNumber);
      final encoded = items
          .map(
            (item) => {
              'id': item.id,
              'title': item.title,
              'ayahNumber': item.ayahNumber,
              'text': item.text,
              'tafsir': item.tafsir,
              'source': item.source,
              'audioUrl': item.audioUrl,
            },
          )
          .toList();
      await file.writeAsString(jsonEncode(encoded), flush: true);
    } catch (_) {
      // نتجاهل أخطاء التخزين غير الحرجة.
    }
  }

  /// تحميل جميع آيات السورة بالرسم العثماني مع التفسير الميسر.
  /// يتحقق أولاً من الذاكرة، ثم من التخزين المحلي على القرص، ثم من API.
  static Future<List<DhikrItem>> fetchSurahAyahs(SurahInfo surah) async {
    if (_cache.containsKey(surah.number)) {
      return _cache[surah.number]!;
    }

    if (surah.ayahs.length >= surah.totalAyahs && surah.ayahs.isNotEmpty) {
      _cache[surah.number] = surah.ayahs;
      return surah.ayahs;
    }

    final diskCached = await _readFromDiskCache(surah);
    if (diskCached != null) {
      return diskCached;
    }

    final uri = Uri.parse(
      'https://api.alquran.cloud/v1/surah/${surah.number}/editions/quran-uthmani,ar.muyassar',
    );

    final client = HttpClient()..connectionTimeout = const Duration(seconds: 12);
    try {
      final request = await client.getUrl(uri);
      final response = await request.close();

      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('HTTP ${response.statusCode}');
      }

      final rawBody = await response.transform(utf8.decoder).join();
      final decoded = jsonDecode(rawBody) as Map<String, dynamic>;
      final editions = decoded['data'] as List<dynamic>;

      if (editions.length < 2) {
        throw const FormatException('Unexpected Quran API response format');
      }

      final textAyahs =
          (editions[0] as Map<String, dynamic>)['ayahs'] as List<dynamic>;
      final tafsirAyahs =
          (editions[1] as Map<String, dynamic>)['ayahs'] as List<dynamic>;

      final result = <DhikrItem>[];
      for (var i = 0; i < textAyahs.length; i++) {
        final ayahMap = textAyahs[i] as Map<String, dynamic>;
        final tafsirMap =
            i < tafsirAyahs.length ? tafsirAyahs[i] as Map<String, dynamic> : null;
        final ayahNumber = (ayahMap['numberInSurah'] as num).toInt();

        result.add(
          DhikrItem(
            id: 's${surah.number}-a$ayahNumber',
            type: ContentType.quran,
            title: 'سورة ${surah.name}',
            ayahNumber: ayahNumber,
            text: (ayahMap['text'] as String).trim(),
            tafsir: (tafsirMap?['text'] as String? ??
                    'لا يتوفر تفسير لهذه الآية حالياً.')
                .trim(),
            source: 'التفسير الميسر',
            audioUrl: buildAudioUrl(surah.number, ayahNumber),
          ),
        );
      }

      _cache[surah.number] = result;
      await _saveToDiskCache(surah.number, result);
      return result;
    } finally {
      client.close(force: true);
    }
  }
}
