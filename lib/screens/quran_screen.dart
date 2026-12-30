import 'package:material_ui/material_ui.dart';

import '../data/quran_repository.dart';
import '../models/dhikr_item.dart';
import '../models/quran_models.dart';
import '../theme/app_theme.dart';

/// شاشة قائمة جميع سور القرآن الكريم (١١٤ سورة) مع بحث في أسماء السور ونصوص الآيات.
class QuranScreen extends StatefulWidget {
  const QuranScreen({
    super.key,
    required this.surahs,
    required this.completedIds,
    required this.onSurahSelected,
    this.onAyahSelected,
    this.loadingSurahNumber,
  });

  final List<SurahInfo> surahs;
  final Set<String> completedIds;
  final ValueChanged<SurahInfo> onSurahSelected;
  final void Function(SurahInfo surah, int ayahIndex)? onAyahSelected;
  final int? loadingSurahNumber;

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<SurahInfo> get _filteredSurahs {
    final trimmed = _query.trim();
    if (trimmed.isEmpty) return widget.surahs;
    final normalized = QuranRepository.normalizeArabic(trimmed);
    return widget.surahs
        .where((s) =>
            QuranRepository.normalizeArabic(s.name).contains(normalized) ||
            s.revelationType.contains(trimmed) ||
            s.number.toString() == trimmed)
        .toList();
  }

  List<AyahSearchResult> get _matchingAyahs {
    if (_query.trim().length < 2) return const [];
    return QuranRepository.searchLoadedAyahs(_query);
  }

  @override
  Widget build(BuildContext context) {
    final surahs = _filteredSurahs;
    final ayahMatches = _matchingAyahs;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'القرآن الكريم',
                  style: AppTheme.uiTextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.emerald,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'جميع السور (${DhikrItem.toArabicDigits(widget.surahs.length)} سورة) • ابحث باسم السورة أو بكلمة داخل الآيات',
                  style: AppTheme.uiTextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  style: AppTheme.uiTextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    hintText: 'ابحث باسم السورة أو نص آية...',
                    hintStyle: AppTheme.uiTextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textMuted,
                    ),
                    prefixIcon: const Icon(
                      Icons.search_rounded,
                      color: AppColors.textSecondary,
                    ),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(
                              Icons.close_rounded,
                              color: AppColors.textSecondary,
                            ),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: AppColors.cardSurface,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide:
                          const BorderSide(color: AppColors.cardBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide:
                          const BorderSide(color: AppColors.cardBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: AppColors.emerald),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
        if (ayahMatches.isNotEmpty) ...[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            sliver: SliverToBoxAdapter(
              child: Text(
                'نتائج داخل الآيات (${DhikrItem.toArabicDigits(ayahMatches.length)})',
                style: AppTheme.uiTextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.emerald,
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
            sliver: SliverList.separated(
              itemCount: ayahMatches.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final match = ayahMatches[index];
                return Material(
                  color: AppColors.cardSurface,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      if (widget.onAyahSelected != null) {
                        widget.onAyahSelected!(match.surah, match.indexInSurah);
                      } else {
                        widget.onSurahSelected(match.surah);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.emerald.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            match.ayah.formattedHeader,
                            style: AppTheme.uiTextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.emerald,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            match.ayah.text,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTheme.quranTextStyle(fontSize: 18),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
        if (surahs.isEmpty && ayahMatches.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Text(
                'لا توجد سورة أو آية محمّلة مطابقة للبحث',
                style: AppTheme.uiTextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          )
        else if (surahs.isNotEmpty) ...[
          if (ayahMatches.isNotEmpty)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              sliver: SliverToBoxAdapter(
                child: Text(
                  'السور المطابقة',
                  style: AppTheme.uiTextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 110),
            sliver: SliverList.separated(
              itemCount: surahs.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final surah = surahs[index];
                final isLoading = widget.loadingSurahNumber == surah.number;
                final isReady = QuranRepository.isFullyLoaded(surah);
                final loadedAyahs = QuranRepository.getLoadedAyahs(surah);
                final completedCount = loadedAyahs
                    .where((a) => widget.completedIds.contains(a.id))
                    .length;

                return _SurahTile(
                  surah: surah,
                  isLoading: isLoading,
                  isOfflineReady: isReady,
                  completedCount: completedCount,
                  onTap: isLoading ? null : () => widget.onSurahSelected(surah),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

class _SurahTile extends StatelessWidget {
  const _SurahTile({
    required this.surah,
    required this.isLoading,
    required this.isOfflineReady,
    required this.completedCount,
    required this.onTap,
  });

  final SurahInfo surah;
  final bool isLoading;
  final bool isOfflineReady;
  final int completedCount;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cardSurface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isLoading
                  ? AppColors.emerald.withValues(alpha: 0.6)
                  : AppColors.cardBorder,
            ),
          ),
          child: Row(
            children: [
              // رقم السورة داخل شارة دائرية خضراء داكنة
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.emeraldSecondaryBg,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.emerald.withValues(alpha: 0.35),
                  ),
                ),
                child: Text(
                  DhikrItem.toArabicDigits(surah.number),
                  style: AppTheme.uiTextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.emerald,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'سورة ${surah.name}',
                      style: AppTheme.uiTextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${surah.revelationType} • ${DhikrItem.toArabicDigits(surah.totalAyahs)} آية',
                      style: AppTheme.uiTextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (isLoading)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.emerald,
                  ),
                )
              else
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (completedCount > 0)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 6),
                        child: Text(
                          '${DhikrItem.toArabicDigits(completedCount)}/${DhikrItem.toArabicDigits(surah.totalAyahs)}',
                          style: AppTheme.uiTextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.emerald,
                          ),
                        ),
                      ),
                    Icon(
                      isOfflineReady
                          ? Icons.check_circle_outline_rounded
                          : Icons.cloud_download_outlined,
                      size: 18,
                      color: isOfflineReady
                          ? AppColors.emerald
                          : AppColors.textMuted,
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
