import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.background,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const AthkariApp());
}

class AthkariApp extends StatelessWidget {
  const AthkariApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'نور الطريق',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      // دعم كامل للغة العربية (من اليمين إلى اليسار)
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const HomeScreen(),
    );
  }
}
