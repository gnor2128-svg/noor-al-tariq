import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// الثيم الداكن والألوان الأساسية المستوحاة من التصميم المرجعي.
class AppColors {
  AppColors._();

  // الخلفيات
  static const Color background = Color(0xFF000000);
  static const Color cardSurface = Color(0xFF141615);
  static const Color cardBorder = Color(0xFF232624);
  static const Color placeholderCard = Color(0xFF111312);
  static const Color placeholderBar = Color(0xFF1C1F1D);

  // شريط التنقل السفلي
  static const Color navBarBackground = Color(0xFF0B0D0C);
  static const Color navBarBorder = Color(0xFF1D211F);
  static const Color navActiveBackground = Color(0xFF10261B);

  // اللون الأخضر الزمردي الأساسي
  static const Color emerald = Color(0xFF2EC476);
  static const Color emeraldSecondaryBg = Color(0xFF15281E);
  static const Color emeraldDarkText = Color(0xFF06160E);

  // النصوص والأيقونات
  static const Color textPrimary = Color(0xFFF5F7F6);
  static const Color textSecondary = Color(0xFF9EA5A1);
  static const Color textMuted = Color(0xFF6F7672);

  // مؤشر التنبيهات
  static const Color notificationDot = Color(0xFFE89E8E);
}

class AppTheme {
  AppTheme._();

  static ThemeData get darkTheme {
    final baseTextTheme = GoogleFonts.cairoTextTheme(
      ThemeData(brightness: Brightness.dark).textTheme,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.emerald,
        onPrimary: AppColors.emeraldDarkText,
        secondary: AppColors.emeraldSecondaryBg,
        onSecondary: AppColors.emerald,
        surface: AppColors.cardSurface,
        onSurface: AppColors.textPrimary,
      ),
      textTheme: baseTextTheme.apply(
        bodyColor: AppColors.textPrimary,
        displayColor: AppColors.textPrimary,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.cardSurface,
        contentTextStyle: GoogleFonts.cairo(
          color: AppColors.textPrimary,
          fontSize: 13,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.cardBorder),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// خط قرآني عربي واضح ومناسب للآيات والأذكار.
  static TextStyle quranTextStyle({double fontSize = 27}) {
    return GoogleFonts.amiri(
      fontSize: fontSize,
      height: 1.95,
      color: AppColors.textPrimary,
      fontWeight: FontWeight.w400,
    );
  }

  /// خط واجهة المستخدم العربي.
  static TextStyle uiTextStyle({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w600,
    Color color = AppColors.textPrimary,
    double? height,
  }) {
    return GoogleFonts.cairo(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
    );
  }
}
