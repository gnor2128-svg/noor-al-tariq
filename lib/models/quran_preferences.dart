/// معلومات القارئ المتاح للتلاوة الصوتية عبر `everyayah.com`.
class ReciterInfo {
  const ReciterInfo({
    required this.id,
    required this.name,
    required this.folder,
  });

  final String id;
  final String name;
  final String folder;

  static const List<ReciterInfo> all = [
    ReciterInfo(
      id: 'alafasy',
      name: 'مشاري راشد العفاسي',
      folder: 'Alafasy_128kbps',
    ),
    ReciterInfo(
      id: 'abdulbasit',
      name: 'عبد الباسط عبد الصمد (مرتل)',
      folder: 'Abdul_Basit_Murattal_192kbps',
    ),
    ReciterInfo(
      id: 'husary',
      name: 'محمود خليل الحصري',
      folder: 'Husary_128kbps',
    ),
    ReciterInfo(
      id: 'maher',
      name: 'ماهر المعيقلي',
      folder: 'MaherAlMuaiqly128kbps',
    ),
    ReciterInfo(
      id: 'ghamadi',
      name: 'سعد الغامدي',
      folder: 'Ghamadi_40kbps',
    ),
  ];

  static ReciterInfo byId(String id) {
    return all.firstWhere(
      (r) => r.id == id,
      orElse: () => all.first,
    );
  }
}

/// وضع تشغيل التلاوة الصوتية.
enum PlaybackMode {
  single,
  continuous,
  repeatAyah;

  String get label {
    switch (this) {
      case PlaybackMode.single:
        return 'آية واحدة';
      case PlaybackMode.continuous:
        return 'تشغيل مستمر';
      case PlaybackMode.repeatAyah:
        return 'تكرار الآية';
    }
  }

  PlaybackMode get next {
    switch (this) {
      case PlaybackMode.single:
        return PlaybackMode.continuous;
      case PlaybackMode.continuous:
        return PlaybackMode.repeatAyah;
      case PlaybackMode.repeatAyah:
        return PlaybackMode.single;
    }
  }

  static PlaybackMode fromName(String? name) {
    return PlaybackMode.values.firstWhere(
      (mode) => mode.name == name,
      orElse: () => PlaybackMode.single,
    );
  }
}

/// مصادر التفسير المدعومة عبر `api.alquran.cloud`.
class TafsirEdition {
  const TafsirEdition({
    required this.id,
    required this.name,
  });

  final String id;
  final String name;

  static const List<TafsirEdition> all = [
    TafsirEdition(id: 'ar.muyassar', name: 'التفسير الميسر'),
    TafsirEdition(id: 'ar.jalalayn', name: 'تفسير الجلالين'),
    TafsirEdition(id: 'ar.baghawi', name: 'تفسير البغوي'),
  ];

  static TafsirEdition byId(String id) {
    return all.firstWhere(
      (e) => e.id == id,
      orElse: () => all.first,
    );
  }
}
