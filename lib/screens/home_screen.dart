import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../data/mock_data.dart';
import '../data/quran_repository.dart';
import '../models/dhikr_item.dart';
import '../models/quran_models.dart';
import '../models/quran_preferences.dart';
import '../services/local_storage_service.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';
import '../widgets/dhikr_modal_card.dart';
import '../widgets/floating_bottom_nav_bar.dart';
import '../widgets/tafsir_bottom_sheet.dart';
import 'azkar_screen.dart';
import 'messages_screen.dart';
import 'more_screen.dart';
import 'quran_screen.dart';

/// الشاشة الرئيسية للتطبيق وتدير شريط التنقل السفلي وجميع الأقسام الخمسة.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  StreamSubscription<PlayerState>? _playerStateSubscription;
  StreamSubscription<void>? _playerCompleteSubscription;

  int _selectedTabIndex = 0;
  String _activeGroupKey = 'featured';
  List<DhikrItem> _activeItems = MockData.featuredItems;
  int _currentIndex = 0;
  bool _isModalVisible = true;
  bool _isPlaying = false;
  bool _isLoadingAudio = false;
  int? _loadingSurahNumber;

  // حالة القراءة والإعدادات
  final Set<String> _completedIds = {};
  late List<DailyMessage> _messages = List.of(MockData.dailyMessages);
  double _quranFontSize = 27;
  bool _dailyRemindersEnabled = true;
  bool _silentNotifications = false;
  bool _autoAdvanceEnabled = false;
  String _reciterId = 'alafasy';
  PlaybackMode _playbackMode = PlaybackMode.single;
  String _tafsirEditionId = 'ar.muyassar';
  BookmarkData? _bookmark;
  late List<ReminderSchedule> _reminderSchedules =
      List.of(NotificationService.defaultSchedules);

  DhikrItem get _currentItem => _activeItems[_currentIndex];
  bool get _hasUnreadMessages => _messages.any((m) => m.isUnread);
  bool get _isCurrentBookmarked => _bookmark?.itemId == _currentItem.id;

  @override
  void initState() {
    super.initState();
    _playerStateSubscription =
        _audioPlayer.onPlayerStateChanged.listen((state) {
      if (!mounted) return;
      setState(() {
        _isPlaying = state == PlayerState.playing;
        if (state == PlayerState.playing ||
            state == PlayerState.paused ||
            state == PlayerState.stopped ||
            state == PlayerState.completed) {
          _isLoadingAudio = false;
        }
      });
    });

    _playerCompleteSubscription =
        _audioPlayer.onPlayerComplete.listen((_) => _handleAudioCompleted());

    NotificationService.instance.initialize(
      onTriggered: _handleReminderTriggered,
    );
    NotificationService.instance.syncSchedules(
      masterEnabled: _dailyRemindersEnabled,
      schedules: _reminderSchedules,
    );
    _restoreState();
  }

  Future<void> _restoreState() async {
    final saved = await LocalStorageService.instance.loadState();
    if (saved == null || !mounted) return;
    setState(() {
      _completedIds
        ..clear()
        ..addAll(saved.completedIds);
      _quranFontSize = saved.quranFontSize;
      _dailyRemindersEnabled = saved.dailyRemindersEnabled;
      _silentNotifications = saved.silentNotifications;
      _autoAdvanceEnabled = saved.autoAdvanceEnabled;
      _reciterId = saved.reciterId;
      _playbackMode = PlaybackMode.fromName(saved.playbackMode);
      _tafsirEditionId = saved.tafsirEditionId;
      _reminderSchedules = saved.reminderSchedules;
      _bookmark = saved.bookmark;
    });
    _syncNotifications();
  }

  Future<void> _persistState() {
    return LocalStorageService.instance.saveState(
      AppPersistedState(
        completedIds: _completedIds,
        quranFontSize: _quranFontSize,
        dailyRemindersEnabled: _dailyRemindersEnabled,
        silentNotifications: _silentNotifications,
        autoAdvanceEnabled: _autoAdvanceEnabled,
        reciterId: _reciterId,
        playbackMode: _playbackMode.name,
        tafsirEditionId: _tafsirEditionId,
        reminderSchedules: _reminderSchedules,
        bookmark: _bookmark,
      ),
    );
  }

  void _toggleBookmark() {
    if (_isCurrentBookmarked) {
      setState(() => _bookmark = null);
      _persistState();
      _showMessage('تمت إزالة علامة التوقف');
      return;
    }

    final saved = BookmarkData(
      itemId: _currentItem.id,
      title: _currentItem.formattedHeader,
      surahOrGroupKey: _activeGroupKey,
      index: _currentIndex,
    );
    setState(() => _bookmark = saved);
    _persistState();
    _showMessage('تم حفظ "${saved.title}" كموضع توقف');
  }

  Future<void> _resumeBookmark() async {
    final bm = _bookmark;
    if (bm == null) return;

    if (bm.surahOrGroupKey.startsWith('surah:')) {
      final numStr = bm.surahOrGroupKey.substring('surah:'.length);
      final surahNum = int.tryParse(numStr);
      if (surahNum != null) {
        final surah = QuranRepository.allSurahs
            .where((s) => s.number == surahNum)
            .firstOrNull;
        if (surah != null) {
          await _openSurahInModal(surah, initialIndex: bm.index);
          return;
        }
      }
    }

    final clamped = bm.index.clamp(0, MockData.featuredItems.length - 1);
    setState(() {
      _activeGroupKey = 'featured';
      _activeItems = MockData.featuredItems;
      _currentIndex = clamped;
      _selectedTabIndex = 0;
      _isModalVisible = true;
    });
  }

  @override
  void dispose() {
    _playerStateSubscription?.cancel();
    _playerCompleteSubscription?.cancel();
    _audioPlayer.dispose();
    NotificationService.instance.cancelAll();
    super.dispose();
  }

  Future<void> _handleAudioCompleted() async {
    if (!mounted) return;
    if (_playbackMode == PlaybackMode.repeatAyah) {
      await _playCurrentAyah();
      return;
    }
    if (_playbackMode == PlaybackMode.continuous &&
        _currentIndex < _activeItems.length - 1) {
      setState(() => _currentIndex++);
      await _playCurrentAyah();
    }
  }

  Future<void> _playCurrentAyah() async {
    final reciter = ReciterInfo.byId(_reciterId);
    final url = QuranRepository.resolveAudioUrl(_currentItem, reciter);
    if (url == null || url.isEmpty) {
      _showMessage('لا يتوفر تسجيل صوتي لهذا الذكر حالياً');
      return;
    }

    try {
      setState(() => _isLoadingAudio = true);
      await _audioPlayer.play(UrlSource(url));
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isPlaying = false;
        _isLoadingAudio = false;
      });
      _showMessage('تعذر تشغيل التلاوة الصوتية، تحقق من الاتصال بالإنترنت');
    }
  }

  void _handleReminderTriggered(ReminderSchedule schedule) {
    if (!mounted) return;
    final newMessage = DailyMessage(
      id: 'notif-${DateTime.now().millisecondsSinceEpoch}',
      title: schedule.title,
      body: schedule.body,
      timeLabel: 'الآن',
      source: _silentNotifications ? 'تنبيه صامت' : 'تنبيه محلي',
      isUnread: true,
    );
    setState(() {
      _messages = [newMessage, ..._messages];
    });
    if (!_silentNotifications) {
      _showMessage('${schedule.title}: ${schedule.body}');
    }
  }

  void _syncNotifications() {
    NotificationService.instance.syncSchedules(
      masterEnabled: _dailyRemindersEnabled,
      schedules: _reminderSchedules,
    );
  }

  Future<void> _stopAudio() async {
    await _audioPlayer.stop();
    if (!mounted) return;
    setState(() {
      _isPlaying = false;
      _isLoadingAudio = false;
    });
  }

  Future<void> _goToPrevious() async {
    if (_currentIndex <= 0) return;
    await _stopAudio();
    setState(() {
      _currentIndex--;
    });
  }

  Future<void> _goToNext() async {
    if (_currentIndex >= _activeItems.length - 1) return;
    await _stopAudio();
    setState(() {
      _currentIndex++;
    });
  }

  Future<void> _toggleAudio() async {
    if (_isPlaying) {
      await _audioPlayer.pause();
      return;
    }
    await _playCurrentAyah();
  }

  Future<void> _openTafsir() async {
    await TafsirBottomSheet.show(
      context,
      _currentItem,
      initialEditionId: _tafsirEditionId,
      onEditionChanged: (editionId) {
        setState(() => _tafsirEditionId = editionId);
        _persistState();
      },
    );
  }

  Future<void> _markAsDone() async {
    await _stopAudio();
    final itemTitle = _currentItem.formattedHeader;
    final hasNext = _currentIndex < _activeItems.length - 1;

    setState(() {
      _completedIds.add(_currentItem.id);
      if (_autoAdvanceEnabled && hasNext) {
        _currentIndex++;
      } else {
        _isModalVisible = false;
      }
    });
    _persistState();

    if (!_autoAdvanceEnabled || !hasNext) {
      _showMessage('تم تسجيل "$itemTitle" كمقروء');
    }
  }

  Future<void> _shareCurrentItem() async {
    final shareText = _currentItem.toShareText();
    await Clipboard.setData(ClipboardData(text: shareText));

    try {
      await SharePlus.instance.share(ShareParams(text: shareText));
    } catch (_) {
      _showMessage('تم نسخ النص إلى الحافظة');
    }
  }

  Future<void> _openSurahInModal(
    SurahInfo surah, {
    int initialIndex = 0,
  }) async {
    await _stopAudio();

    if (QuranRepository.isFullyLoaded(surah)) {
      final ayahs = await QuranRepository.fetchSurahAyahs(surah);
      if (!mounted) return;
      final clamped =
          ayahs.isEmpty ? 0 : initialIndex.clamp(0, ayahs.length - 1);
      setState(() {
        _activeGroupKey = 'surah:${surah.number}';
        _activeItems = ayahs;
        _currentIndex = clamped;
        _selectedTabIndex = 0;
        _isModalVisible = true;
      });
      return;
    }

    setState(() => _loadingSurahNumber = surah.number);
    try {
      final ayahs = await QuranRepository.fetchSurahAyahs(surah);
      if (!mounted) return;
      final clamped =
          ayahs.isEmpty ? 0 : initialIndex.clamp(0, ayahs.length - 1);
      setState(() {
        _loadingSurahNumber = null;
        _activeGroupKey = 'surah:${surah.number}';
        _activeItems = ayahs;
        _currentIndex = clamped;
        _selectedTabIndex = 0;
        _isModalVisible = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingSurahNumber = null);
      if (surah.ayahs.isNotEmpty) {
        final clamped = initialIndex.clamp(0, surah.ayahs.length - 1);
        setState(() {
          _activeGroupKey = 'surah:${surah.number}';
          _activeItems = surah.ayahs;
          _currentIndex = clamped;
          _selectedTabIndex = 0;
          _isModalVisible = true;
        });
        _showMessage(
          'تم عرض الآيات المحفوظة محلياً من سورة ${surah.name} (تعذر الاتصال بالخادم)',
        );
      } else {
        _showMessage(
          'تعذر تحميل سورة ${surah.name}، تحقق من الاتصال بالإنترنت وحاول مجدداً',
        );
      }
    }
  }

  void _markMessageRead(String messageId) {
    setState(() {
      _messages = _messages
          .map((m) => m.id == messageId ? m.copyWith(isUnread: false) : m)
          .toList();
    });
  }

  void _markAllMessagesRead() {
    setState(() {
      _messages = _messages.map((m) => m.copyWith(isUnread: false)).toList();
    });
    _showMessage('تم تحديد جميع الرسائل كمقروءة');
  }

  void _onTabSelected(int index) {
    setState(() {
      _selectedTabIndex = index;
      if (index == 0 && !_isModalVisible) {
        _isModalVisible = true;
      }
    });
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            // محتوى القسم الحالي
            Positioned.fill(child: _buildCurrentTab()),

            // البطاقة العائمة للآية/الذكر في القسم الرئيسي
            if (_selectedTabIndex == 0 && _isModalVisible)
              Positioned(
                left: 16,
                right: 16,
                bottom: 104,
                child: DhikrModalCard(
                  item: _currentItem,
                  hasPrevious: _currentIndex > 0,
                  hasNext: _currentIndex < _activeItems.length - 1,
                  isPlaying: _isPlaying,
                  isLoadingAudio: _isLoadingAudio,
                  isBookmarked: _isCurrentBookmarked,
                  onBookmarkToggle: _toggleBookmark,
                  fontSize: _quranFontSize,
                  onPrevious: _goToPrevious,
                  onNext: _goToNext,
                  onPlayToggle: _toggleAudio,
                  onTafsir: _openTafsir,
                  onDone: _markAsDone,
                  onShare: _shareCurrentItem,
                ),
              ),

            // شريط التنقل السفلي العائم
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                top: false,
                child: FloatingBottomNavBar(
                  currentIndex: _selectedTabIndex,
                  onTap: _onTabSelected,
                  showMessagesBadge: _hasUnreadMessages,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentTab() {
    switch (_selectedTabIndex) {
      case 0:
        return _buildHomeBackdrop();
      case 1:
        return MessagesScreen(
          messages: _messages,
          onMarkRead: _markMessageRead,
          onMarkAllRead: _markAllMessagesRead,
        );
      case 2:
        return QuranScreen(
          surahs: QuranRepository.allSurahs,
          completedIds: _completedIds,
          loadingSurahNumber: _loadingSurahNumber,
          onSurahSelected: (surah) => _openSurahInModal(surah),
          onAyahSelected: (surah, ayahIndex) =>
              _openSurahInModal(surah, initialIndex: ayahIndex),
        );
      case 3:
        return AzkarScreen(
          categories: MockData.azkarCategories,
          completedIds: _completedIds,
          quranFontSize: _quranFontSize,
          onDhikrCompleted: (id) {
            setState(() => _completedIds.add(id));
            _persistState();
          },
        );
      case 4:
        return MoreScreen(
          quranFontSize: _quranFontSize,
          onFontSizeChanged: (value) {
            setState(() => _quranFontSize = value);
            _persistState();
          },
          dailyRemindersEnabled: _dailyRemindersEnabled,
          onRemindersToggled: (value) {
            setState(() => _dailyRemindersEnabled = value);
            _syncNotifications();
            _persistState();
          },
          silentNotifications: _silentNotifications,
          onSilentNotificationsToggled: (value) {
            setState(() => _silentNotifications = value);
            _persistState();
          },
          schedules: _reminderSchedules,
          onScheduleToggled: (id, enabled) {
            setState(() {
              _reminderSchedules = _reminderSchedules
                  .map((s) => s.id == id ? s.copyWith(enabled: enabled) : s)
                  .toList();
            });
            _syncNotifications();
            _persistState();
          },
          onScheduleTimeChanged: (id, time) {
            setState(() {
              _reminderSchedules = _reminderSchedules
                  .map((s) => s.id == id
                      ? s.copyWith(hour: time.hour, minute: time.minute)
                      : s)
                  .toList();
            });
            _syncNotifications();
            _persistState();
            _showMessage('تم تحديث وقت التنبيه بنجاح');
          },
          onTestNotification: () {
            NotificationService.instance.triggerTestNotification();
          },
          autoAdvanceEnabled: _autoAdvanceEnabled,
          onAutoAdvanceToggled: (value) {
            setState(() => _autoAdvanceEnabled = value);
            _persistState();
          },
          reciterId: _reciterId,
          onReciterChanged: (value) {
            setState(() => _reciterId = value);
            _persistState();
            _stopAudio();
            _showMessage('تم اختيار القارئ ${ReciterInfo.byId(value).name}');
          },
          playbackMode: _playbackMode,
          onPlaybackModeChanged: (mode) {
            setState(() => _playbackMode = mode);
            _persistState();
          },
          tafsirEditionId: _tafsirEditionId,
          onTafsirEditionChanged: (editionId) {
            setState(() => _tafsirEditionId = editionId);
            _persistState();
          },
          completedCount: _completedIds.length,
          onResetProgress: () {
            setState(() => _completedIds.clear());
            _persistState();
            _showMessage('تمت إعادة ضبط سجل القراءة');
          },
        );
      default:
        return _buildHomeBackdrop();
    }
  }

  /// خلفية الشاشة الرئيسية (تحاكي الهيكل الهادئ خلف البطاقة العائمة).
  Widget _buildHomeBackdrop() {
    if (!_isModalVisible) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 96),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: const BoxDecoration(
                  color: AppColors.emeraldSecondaryBg,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: AppColors.emerald,
                  size: 34,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'تمت القراءة بحمد الله',
                style: AppTheme.uiTextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'المقروء حتى الآن: ${DhikrItem.toArabicDigits(_completedIds.length)}',
                style: AppTheme.uiTextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 22),
              ElevatedButton(
                onPressed: () {
                  setState(() => _isModalVisible = true);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.emerald,
                  foregroundColor: AppColors.emeraldDarkText,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  'عرض الذكر مرة أخرى',
                  style: AppTheme.uiTextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.emeraldDarkText,
                  ),
                ),
              ),
              if (_bookmark != null) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _resumeBookmark,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.emerald,
                    side: BorderSide(
                      color: AppColors.emerald.withValues(alpha: 0.45),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.bookmark_rounded, size: 18),
                  label: Text(
                    'متابعة من ${_bookmark!.title}',
                    style: AppTheme.uiTextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.emerald,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    // عناصر خلفية خافتة تبرز البطاقة العائمة في المنتصف.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: AppColors.placeholderCard,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 110,
                height: 22,
                decoration: BoxDecoration(
                  color: AppColors.placeholderCard,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              const Spacer(),
              Container(
                width: 96,
                height: 28,
                decoration: BoxDecoration(
                  color: AppColors.placeholderCard,
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          Container(
            width: 210,
            height: 22,
            decoration: BoxDecoration(
              color: AppColors.placeholderCard,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: 180,
            height: 16,
            decoration: BoxDecoration(
              color: AppColors.placeholderCard,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.placeholderCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.cardBorder.withValues(alpha: 0.45),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 160,
                  height: 14,
                  decoration: BoxDecoration(
                    color: AppColors.placeholderBar,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  height: 12,
                  decoration: BoxDecoration(
                    color: AppColors.placeholderBar,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  height: 12,
                  decoration: BoxDecoration(
                    color: AppColors.placeholderBar,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
