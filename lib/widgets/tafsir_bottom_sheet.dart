import 'package:material_ui/material_ui.dart';

import '../data/quran_repository.dart';
import '../models/dhikr_item.dart';
import '../models/quran_preferences.dart';
import '../theme/app_theme.dart';

/// نافذة فرعية (Bottom Sheet) لعرض تفسير الآية مع دعم التبديل بين عدة مصادر تفسير.
class TafsirBottomSheet extends StatefulWidget {
  const TafsirBottomSheet({
    super.key,
    required this.item,
    this.initialEditionId = 'ar.muyassar',
    this.onEditionChanged,
  });

  final DhikrItem item;
  final String initialEditionId;
  final ValueChanged<String>? onEditionChanged;

  static Future<void> show(
    BuildContext context,
    DhikrItem item, {
    String initialEditionId = 'ar.muyassar',
    ValueChanged<String>? onEditionChanged,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Directionality(
        textDirection: TextDirection.rtl,
        child: TafsirBottomSheet(
          item: item,
          initialEditionId: initialEditionId,
          onEditionChanged: onEditionChanged,
        ),
      ),
    );
  }

  @override
  State<TafsirBottomSheet> createState() => _TafsirBottomSheetState();
}

class _TafsirBottomSheetState extends State<TafsirBottomSheet> {
  late String _selectedEditionId = widget.initialEditionId;
  late String _displayText = widget.item.tafsir;
  bool _isLoading = false;
  String? _statusNote;

  @override
  void initState() {
    super.initState();
    if (widget.item.type == ContentType.quran &&
        _selectedEditionId != 'ar.muyassar') {
      _loadEdition(_selectedEditionId);
    }
  }

  Future<void> _loadEdition(String editionId) async {
    final edition = TafsirEdition.byId(editionId);
    setState(() {
      _selectedEditionId = editionId;
      _statusNote = null;
    });
    widget.onEditionChanged?.call(editionId);

    if (edition.id == 'ar.muyassar') {
      setState(() {
        _isLoading = false;
        _displayText = widget.item.tafsir;
      });
      return;
    }

    final pair = QuranRepository.extractSurahAndAyah(widget.item);
    if (pair == null) {
      setState(() {
        _isLoading = false;
        _displayText = widget.item.tafsir;
      });
      return;
    }

    setState(() => _isLoading = true);
    try {
      final fetched = await QuranRepository.fetchTafsirForAyah(
        surahNumber: pair.$1,
        ayahNumber: pair.$2,
        edition: edition,
        fallbackTafsir: widget.item.tafsir,
      );
      if (!mounted || _selectedEditionId != editionId) return;
      setState(() {
        _isLoading = false;
        _displayText = fetched;
      });
    } catch (_) {
      if (!mounted || _selectedEditionId != editionId) return;
      setState(() {
        _isLoading = false;
        _displayText = widget.item.tafsir;
        _statusNote = 'تعذر تحميل ${edition.name} حالياً، تم عرض التفسير الميسر.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isQuran = widget.item.type == ContentType.quran;
    final activeEdition = TafsirEdition.byId(_selectedEditionId);

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.8,
      ),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.textMuted.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            isQuran
                ? 'تفسير ${widget.item.formattedHeader}'
                : 'شرح ${widget.item.formattedHeader}',
            textAlign: TextAlign.center,
            style: AppTheme.uiTextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.emerald,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isQuran ? activeEdition.name : (widget.item.source ?? ''),
            textAlign: TextAlign.center,
            style: AppTheme.uiTextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          if (isQuran) ...[
            const SizedBox(height: 14),
            Wrap(
              alignment: WrapAlignment.center,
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
                        color: _selectedEditionId == edition.id
                            ? AppColors.emeraldDarkText
                            : AppColors.textSecondary,
                      ),
                    ),
                    selected: _selectedEditionId == edition.id,
                    selectedColor: AppColors.emerald,
                    backgroundColor: AppColors.background,
                    side: BorderSide(
                      color: _selectedEditionId == edition.id
                          ? AppColors.emerald
                          : AppColors.cardBorder,
                    ),
                    showCheckmark: false,
                    onSelected: (_) => _loadEdition(edition.id),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.background.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Text(
                      widget.item.text,
                      textAlign: TextAlign.center,
                      style: AppTheme.quranTextStyle(fontSize: 20),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_statusNote != null) ...[
                    Text(
                      _statusNote!,
                      textAlign: TextAlign.center,
                      style: AppTheme.uiTextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.notificationDot,
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  if (_isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppColors.emerald,
                          strokeWidth: 2.5,
                        ),
                      ),
                    )
                  else
                    Text(
                      _displayText,
                      textAlign: TextAlign.justify,
                      style: AppTheme.uiTextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textPrimary,
                        height: 1.85,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 46,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.emerald,
                foregroundColor: AppColors.emeraldDarkText,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                'إغلاق',
                style: AppTheme.uiTextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.emeraldDarkText,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
