import '../models/dhikr_item.dart';
import '../models/quran_models.dart';

/// بيانات تجريبية (Mock Data) منظمة بطريقة تسمح بإضافة باقي السور والأذكار بسهولة.
/// يمكن لاحقاً استبدالها بملفات JSON محلية أو API أو قاعدة بيانات SQLite.
class MockData {
  MockData._();

  /// القائمة الرئيسية المعروضة في نافذة العرض (تبدأ بسورة آل عمران الآية 189).
  static const List<DhikrItem> featuredItems = [
    DhikrItem(
      id: 'ali-imran-189',
      type: ContentType.quran,
      title: 'سورة آل عمران',
      ayahNumber: 189,
      text:
          'وَلِلَّهِ مُلْكُ السَّمَوَاتِ وَالْأَرْضِ ۗ وَاللَّهُ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ',
      tafsir:
          'ولله وحده ملك السماوات والأرض وما فيهما، يتصرف فيهما بقدرته وحكمته، والله على كل شيء قدير لا يعجزه شيء في الأرض ولا في السماء.',
      source: 'التفسير الميسر',
      audioUrl: 'https://everyayah.com/data/Alafasy_128kbps/003189.mp3',
    ),
    DhikrItem(
      id: 'ali-imran-190',
      type: ContentType.quran,
      title: 'سورة آل عمران',
      ayahNumber: 190,
      text:
          'إِنَّ فِي خَلْقِ السَّمَوَاتِ وَالْأَرْضِ وَاخْتِلَافِ اللَّيْلِ وَالنَّهَارِ لَآيَاتٍ لِّأُولِي الْأَلْبَابِ',
      tafsir:
          'إن في خلق السماوات والأرض، وارتفاع السماوات واتساعها، وما في الأرض من جبال وسهول وبحار، وتعاقب الليل والنهار، لدلالات واضحة على وحدانية الله لأصحاب العقول السليمة.',
      source: 'التفسير الميسر',
      audioUrl: 'https://everyayah.com/data/Alafasy_128kbps/003190.mp3',
    ),
    DhikrItem(
      id: 'ali-imran-191',
      type: ContentType.quran,
      title: 'سورة آل عمران',
      ayahNumber: 191,
      text:
          'الَّذِينَ يَذْكُرُونَ اللَّهَ قِيَامًا وَقُعُودًا وَعَلَىٰ جُنُوبِهِمْ وَيَتَفَكَّرُونَ فِي خَلْقِ السَّمَوَاتِ وَالْأَرْضِ',
      tafsir:
          'هم الذين يذكرون الله في جميع أحوالهم: قائمين، وقاعدين، ومضطجعين على جنوبهم، ويتأملون في خلق السماوات والأرض ليزدادوا إيماناً وتعظيماً لخالقهم.',
      source: 'التفسير الميسر',
      audioUrl: 'https://everyayah.com/data/Alafasy_128kbps/003191.mp3',
    ),
  ];

  /// قائمة السور القرآنية لقسم "قرآن" (نماذج مكتملة جاهزة للتوسع).
  static const List<SurahInfo> surahs = [
    SurahInfo(
      number: 1,
      name: 'الفاتحة',
      revelationType: 'مكية',
      totalAyahs: 7,
      ayahs: [
        DhikrItem(
          id: 'fatiha-1',
          type: ContentType.quran,
          title: 'سورة الفاتحة',
          ayahNumber: 1,
          text: 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
          tafsir:
              'أبدأ قراءتي مستعيناً بالله تعالى، الرحمن ذي الرحمة الواسعة، الرحيم بعباده المؤمنين.',
          source: 'التفسير الميسر',
          audioUrl: 'https://everyayah.com/data/Alafasy_128kbps/001001.mp3',
        ),
        DhikrItem(
          id: 'fatiha-2',
          type: ContentType.quran,
          title: 'سورة الفاتحة',
          ayahNumber: 2,
          text: 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
          tafsir:
              'الثناء الكامل لله تعالى وحده بجميع صفات الكمال، وهو خالق جميع المخلوقات ومدبر شؤونها.',
          source: 'التفسير الميسر',
          audioUrl: 'https://everyayah.com/data/Alafasy_128kbps/001002.mp3',
        ),
        DhikrItem(
          id: 'fatiha-3',
          type: ContentType.quran,
          title: 'سورة الفاتحة',
          ayahNumber: 3,
          text: 'الرَّحْمَٰنِ الرَّحِيمِ',
          tafsir:
              'الرحمن الذي وسعت رحمته جميع الخلق، والرحيم بالمؤمنين يهديهم ويكرمهم.',
          source: 'التفسير الميسر',
          audioUrl: 'https://everyayah.com/data/Alafasy_128kbps/001003.mp3',
        ),
        DhikrItem(
          id: 'fatiha-4',
          type: ContentType.quran,
          title: 'سورة الفاتحة',
          ayahNumber: 4,
          text: 'مَالِكِ يَوْمِ الدِّينِ',
          tafsir: 'وهو سبحانه وحده مالك يوم الجزاء والحساب (يوم القيامة).',
          source: 'التفسير الميسر',
          audioUrl: 'https://everyayah.com/data/Alafasy_128kbps/001004.mp3',
        ),
        DhikrItem(
          id: 'fatiha-5',
          type: ContentType.quran,
          title: 'سورة الفاتحة',
          ayahNumber: 5,
          text: 'إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ',
          tafsir: 'إياك وحدك نخص بالعبادة، وإياك وحدك نطلب منك العون في كل أمر.',
          source: 'التفسير الميسر',
          audioUrl: 'https://everyayah.com/data/Alafasy_128kbps/001005.mp3',
        ),
        DhikrItem(
          id: 'fatiha-6',
          type: ContentType.quran,
          title: 'سورة الفاتحة',
          ayahNumber: 6,
          text: 'اهْدِنَا الصِّرَاطَ الْمُسْتَقِيمَ',
          tafsir: 'دلّنا وأرشدنا وثبّتنا على الطريق القويم الذي لا اعوجاج فيه، وهو الإسلام.',
          source: 'التفسير الميسر',
          audioUrl: 'https://everyayah.com/data/Alafasy_128kbps/001006.mp3',
        ),
        DhikrItem(
          id: 'fatiha-7',
          type: ContentType.quran,
          title: 'سورة الفاتحة',
          ayahNumber: 7,
          text:
              'صِرَاطَ الَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ الْمَغْضُوبِ عَلَيْهِمْ وَلَا الضَّالِّينَ',
          tafsir:
              'طريق الذين أنعمت عليهم من النبيين والصديقين والشهداء والصالحين، غير طريق المغضوب عليهم ولا الضالين.',
          source: 'التفسير الميسر',
          audioUrl: 'https://everyayah.com/data/Alafasy_128kbps/001007.mp3',
        ),
      ],
    ),
    SurahInfo(
      number: 3,
      name: 'آل عمران',
      revelationType: 'مدنية',
      totalAyahs: 200,
      ayahs: featuredItems,
    ),
    SurahInfo(
      number: 112,
      name: 'الإخلاص',
      revelationType: 'مكية',
      totalAyahs: 4,
      ayahs: [
        DhikrItem(
          id: 'ikhlas-1',
          type: ContentType.quran,
          title: 'سورة الإخلاص',
          ayahNumber: 1,
          text: 'قُلْ هُوَ اللَّهُ أَحَدٌ',
          tafsir: 'قل أيها الرسول: هو الله الواحد الأحد المتفرد بصفات الكمال.',
          source: 'التفسير الميسر',
          audioUrl: 'https://everyayah.com/data/Alafasy_128kbps/112001.mp3',
        ),
        DhikrItem(
          id: 'ikhlas-2',
          type: ContentType.quran,
          title: 'سورة الإخلاص',
          ayahNumber: 2,
          text: 'اللَّهُ الصَّمَدُ',
          tafsir: 'الله وحده المقصود في قضاء الحوائج على الدوام.',
          source: 'التفسير الميسر',
          audioUrl: 'https://everyayah.com/data/Alafasy_128kbps/112002.mp3',
        ),
        DhikrItem(
          id: 'ikhlas-3',
          type: ContentType.quran,
          title: 'سورة الإخلاص',
          ayahNumber: 3,
          text: 'لَمْ يَلِدْ وَلَمْ يُولَدْ',
          tafsir: 'ليس له ولد ولا والد ولا صاحبة، تعالى وتقدس.',
          source: 'التفسير الميسر',
          audioUrl: 'https://everyayah.com/data/Alafasy_128kbps/112003.mp3',
        ),
        DhikrItem(
          id: 'ikhlas-4',
          type: ContentType.quran,
          title: 'سورة الإخلاص',
          ayahNumber: 4,
          text: 'وَلَمْ يَكُن لَّهُ كُفُوًا أَحَدٌ',
          tafsir: 'ولم يكن له مماثلاً ولا مشابهاً أحد من خلقه.',
          source: 'التفسير الميسر',
          audioUrl: 'https://everyayah.com/data/Alafasy_128kbps/112004.mp3',
        ),
      ],
    ),
    SurahInfo(
      number: 113,
      name: 'الفلق',
      revelationType: 'مكية',
      totalAyahs: 5,
      ayahs: [
        DhikrItem(
          id: 'falaq-1',
          type: ContentType.quran,
          title: 'سورة الفلق',
          ayahNumber: 1,
          text: 'قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ',
          tafsir: 'قل: أعتصم وأتحصن برب الصبح وخالقه.',
          source: 'التفسير الميسر',
          audioUrl: 'https://everyayah.com/data/Alafasy_128kbps/113001.mp3',
        ),
        DhikrItem(
          id: 'falaq-2',
          type: ContentType.quran,
          title: 'سورة الفلق',
          ayahNumber: 2,
          text: 'مِن شَرِّ مَا خَلَقَ',
          tafsir: 'من شر جميع المخلوقات وأذاها.',
          source: 'التفسير الميسر',
          audioUrl: 'https://everyayah.com/data/Alafasy_128kbps/113002.mp3',
        ),
        DhikrItem(
          id: 'falaq-3',
          type: ContentType.quran,
          title: 'سورة الفلق',
          ayahNumber: 3,
          text: 'وَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ',
          tafsir: 'ومن شر ليل شديد الظلمة إذا دخل وتغلغل.',
          source: 'التفسير الميسر',
          audioUrl: 'https://everyayah.com/data/Alafasy_128kbps/113003.mp3',
        ),
        DhikrItem(
          id: 'falaq-4',
          type: ContentType.quran,
          title: 'سورة الفلق',
          ayahNumber: 4,
          text: 'وَمِن شَرِّ النَّفَّاثَاتِ فِي الْعُقَدِ',
          tafsir: 'ومن شر السواحر اللاتي ينفثن في العقد لإيذاء الناس.',
          source: 'التفسير الميسر',
          audioUrl: 'https://everyayah.com/data/Alafasy_128kbps/113004.mp3',
        ),
        DhikrItem(
          id: 'falaq-5',
          type: ContentType.quran,
          title: 'سورة الفلق',
          ayahNumber: 5,
          text: 'وَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ',
          tafsir: 'ومن شر حاسد يتمنى زوال النعمة عن غيره إذا أظهر حسده.',
          source: 'التفسير الميسر',
          audioUrl: 'https://everyayah.com/data/Alafasy_128kbps/113005.mp3',
        ),
      ],
    ),
    SurahInfo(
      number: 114,
      name: 'الناس',
      revelationType: 'مكية',
      totalAyahs: 6,
      ayahs: [
        DhikrItem(
          id: 'nas-1',
          type: ContentType.quran,
          title: 'سورة الناس',
          ayahNumber: 1,
          text: 'قُلْ أَعُوذُ بِرَبِّ النَّاسِ',
          tafsir: 'قل: أعتصم وألتجئ برب الناس جميعاً ومربيهم.',
          source: 'التفسير الميسر',
          audioUrl: 'https://everyayah.com/data/Alafasy_128kbps/114001.mp3',
        ),
        DhikrItem(
          id: 'nas-2',
          type: ContentType.quran,
          title: 'سورة الناس',
          ayahNumber: 2,
          text: 'مَلِكِ النَّاسِ',
          tafsir: 'المالك المتصرف في شؤون الناس، لا غنى لهم عنه.',
          source: 'التفسير الميسر',
          audioUrl: 'https://everyayah.com/data/Alafasy_128kbps/114002.mp3',
        ),
        DhikrItem(
          id: 'nas-3',
          type: ContentType.quran,
          title: 'سورة الناس',
          ayahNumber: 3,
          text: 'إِلَٰهِ النَّاسِ',
          tafsir: 'معبود الناس بحق لا معبود بحق سواه.',
          source: 'التفسير الميسر',
          audioUrl: 'https://everyayah.com/data/Alafasy_128kbps/114003.mp3',
        ),
        DhikrItem(
          id: 'nas-4',
          type: ContentType.quran,
          title: 'سورة الناس',
          ayahNumber: 4,
          text: 'مِن شَرِّ الْوَسْوَاسِ الْخَنَّاسِ',
          tafsir: 'من شر الشيطان الذي يوسوس ثم يختفي عند ذكر الله.',
          source: 'التفسير الميسر',
          audioUrl: 'https://everyayah.com/data/Alafasy_128kbps/114004.mp3',
        ),
        DhikrItem(
          id: 'nas-5',
          type: ContentType.quran,
          title: 'سورة الناس',
          ayahNumber: 5,
          text: 'الَّذِي يُوَسْوِسُ فِي صُدُورِ النَّاسِ',
          tafsir: 'الذي يلقي الشبهات والوساوس في قلوب الناس.',
          source: 'التفسير الميسر',
          audioUrl: 'https://everyayah.com/data/Alafasy_128kbps/114005.mp3',
        ),
        DhikrItem(
          id: 'nas-6',
          type: ContentType.quran,
          title: 'سورة الناس',
          ayahNumber: 6,
          text: 'مِنَ الْجِنَّةِ وَالنَّاسِ',
          tafsir: 'من شياطين الجن وشياطين الإنس.',
          source: 'التفسير الميسر',
          audioUrl: 'https://everyayah.com/data/Alafasy_128kbps/114006.mp3',
        ),
      ],
    ),
  ];

  /// تصنيفات أذكار المسلم مع عدد التكرار لكل ذكر.
  static const List<AzkarCategory> azkarCategories = [
    AzkarCategory(
      id: 'morning',
      title: 'أذكار الصباح',
      subtitle: 'بداية يومك بذكر الله وطمأنينة القلب',
      items: [
        DhikrItem(
          id: 'morning-1',
          type: ContentType.dhikr,
          title: 'أذكار الصباح',
          text:
              'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
          tafsir: 'يُقال في الصباح إقراراً بملك الله وحمده وتوحيده، وطلب خير اليوم.',
          source: 'صحيح مسلم',
          repeatCount: 1,
        ),
        DhikrItem(
          id: 'morning-2',
          type: ContentType.dhikr,
          title: 'أذكار الصباح',
          text:
              'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، عَدَدَ خَلْقِهِ، وَرِضَا نَفْسِهِ، وَزِنَةَ عَرْشِهِ، وَمِدَادَ كَلِمَاتِهِ',
          tafsir: 'ذكر عظيم الأجر يثقل الميزان ويقال ثلاث مرات في الصباح.',
          source: 'صحيح مسلم',
          repeatCount: 3,
        ),
        DhikrItem(
          id: 'morning-3',
          type: ContentType.dhikr,
          title: 'أذكار الصباح',
          text:
              'رَضِيتُ بِاللَّهِ رَبًّا، وَبِالْإِسْلَامِ دِينًا، وَبِمُحَمَّدٍ صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ نَبِيًّا',
          tafsir:
              'من قالها ثلاثاً حين يصبح وثلاثاً حين يمسي كان حقاً على الله أن يرضيه يوم القيامة.',
          source: 'مسند أحمد',
          repeatCount: 3,
        ),
      ],
    ),
    AzkarCategory(
      id: 'evening',
      title: 'أذكار المساء',
      subtitle: 'سكينة المساء والحصن اليومي',
      items: [
        DhikrItem(
          id: 'evening-1',
          type: ContentType.dhikr,
          title: 'أذكار المساء',
          text:
              'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ',
          tafsir: 'يُقال في المساء استحضاراً لنعمة الله وحفظه في الليل.',
          source: 'صحيح مسلم',
          repeatCount: 1,
        ),
        DhikrItem(
          id: 'evening-2',
          type: ContentType.dhikr,
          title: 'أذكار المساء',
          text:
              'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
          tafsir: 'تحصين نبوي عظيم يُقال ثلاث مرات في المساء.',
          source: 'صحيح مسلم',
          repeatCount: 3,
        ),
      ],
    ),
    AzkarCategory(
      id: 'after-prayer',
      title: 'أذكار بعد الصلاة',
      subtitle: 'التسبيح والتحميد والتكبير دبر الصلوات',
      items: [
        DhikrItem(
          id: 'prayer-1',
          type: ContentType.dhikr,
          title: 'أذكار بعد الصلاة',
          text: 'أَسْتَغْفِرُ اللَّهَ',
          tafsir: 'يُستحب الاستغفار ثلاثاً فور السلام من الصلاة المكتوبة.',
          source: 'صحيح مسلم',
          repeatCount: 3,
        ),
        DhikrItem(
          id: 'prayer-2',
          type: ContentType.dhikr,
          title: 'أذكار بعد الصلاة',
          text: 'سُبْحَانَ اللَّهِ',
          tafsir: 'تسبيح الله ثلاثاً وثلاثين مرة بعد كل صلاة مكتوبة.',
          source: 'متفق عليه',
          repeatCount: 33,
        ),
        DhikrItem(
          id: 'prayer-3',
          type: ContentType.dhikr,
          title: 'أذكار بعد الصلاة',
          text: 'الْحَمْدُ لِلَّهِ',
          tafsir: 'حمد الله ثلاثاً وثلاثين مرة بعد كل صلاة مكتوبة.',
          source: 'متفق عليه',
          repeatCount: 33,
        ),
        DhikrItem(
          id: 'prayer-4',
          type: ContentType.dhikr,
          title: 'أذكار بعد الصلاة',
          text: 'اللَّهُ أَكْبَرُ',
          tafsir: 'تكبير الله ثلاثاً وثلاثين مرة، ثم تمام المائة بقول لا إله إلا الله وحده لا شريك له.',
          source: 'متفق عليه',
          repeatCount: 33,
        ),
      ],
    ),
    AzkarCategory(
      id: 'sleep',
      title: 'أذكار النوم',
      subtitle: 'أذكار الطمأنينة قبل النوم',
      items: [
        DhikrItem(
          id: 'sleep-1',
          type: ContentType.dhikr,
          title: 'أذكار النوم',
          text: 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا',
          tafsir: 'دعاء النوم الثابت عن النبي صلى الله عليه وسلم.',
          source: 'صحيح البخاري',
          repeatCount: 1,
        ),
        DhikrItem(
          id: 'sleep-2',
          type: ContentType.dhikr,
          title: 'أذكار النوم',
          text: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ',
          tafsir: 'كلمتان خفيفتان على اللسان ثقيلتان في الميزان حبيبتان إلى الرحمن.',
          source: 'صحيح البخاري',
          repeatCount: 3,
        ),
      ],
    ),
  ];

  /// رسائل تذكير يومية لقسم "رسائل أذكاري".
  static const List<DailyMessage> dailyMessages = [
    DailyMessage(
      id: 'msg-1',
      title: 'تذكير الصباح',
      body: 'لا تنسَ أذكار الصباح اليوم؛ فهي حصنك اليومي وطمأنينة قلبك في بداية كل يوم.',
      timeLabel: 'اليوم • ٦:٣٠ ص',
      source: 'أذكاري',
      isUnread: true,
    ),
    DailyMessage(
      id: 'msg-2',
      title: 'آية وتأمل',
      body: '﴿وَلِلَّهِ مُلْكُ السَّمَوَاتِ وَالْأَرْضِ ۗ وَاللَّهُ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ﴾\nتذكّر أن كل أمرك بيد القادر سبحانه.',
      timeLabel: 'اليوم • ٩:٠٠ ص',
      source: 'سورة آل عمران: ١٨٩',
      isUnread: true,
    ),
    DailyMessage(
      id: 'msg-3',
      title: 'فضل الاستغفار',
      body: 'قال رسول الله ﷺ: «مَن لَزِمَ الاستغفارَ جعل الله له من كل همّ فرجاً، ومن كل ضيق مخرجاً».',
      timeLabel: 'أمس • ٨:١٥ م',
      source: 'رسائل أذكاري',
      isUnread: false,
    ),
    DailyMessage(
      id: 'msg-4',
      title: 'وِردك القرآني',
      body: 'قليل دائم خير من كثير منقطع؛ حافظ على قراءة ولو آيات يسيرة كل يوم.',
      timeLabel: 'أمس • ١٠:٠٠ م',
      source: 'تذكير يومي',
      isUnread: false,
    ),
  ];
}
