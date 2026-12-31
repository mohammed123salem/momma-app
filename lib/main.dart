import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'firebase_options.dart'; // بيعمله أمر flutterfire configure
import 'screens/auth/splash_screen.dart';
import 'services/api_client.dart';
import 'services/error_reporter.dart';
import 'services/local_storage.dart';
import 'services/settings_service.dart';
import 'theme/app_theme.dart';
import 'widgets/web_frame.dart';

void main() {
  // المنطقة (Zone) بتلقط الأخطاء اللي بتصير بالخلفية، وخصوصًا على الويب.
  runZonedGuarded(_start, ErrorReporter.instance.uncaught);
}

Future<void> _start() async {
  // لازم قبل أي await، عشان Flutter يكون جاهز.
  WidgetsFlutterBinding.ensureInitialized();
  ErrorReporter.instance.install();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await LocalStorage.init();
  SettingsService.instance.load();
  unawaited(ApiClient.instance.wakeUp()); // بالخلفية، بدون ما نستنى
  runApp(const MommaApp());
}

// StatefulWidget لأن اللغة والوضع الليلي بيأثروا على كل التطبيق،
// فالـ setState لازم تكون بأعلى مكان بالشجرة.
class MommaApp extends StatefulWidget {
  const MommaApp({super.key});

  // أي شاشة بتغيّر الإعدادات بتنادي هاي الدالة: MommaApp.refresh(context)
  static void refresh(BuildContext context) {
    context.findAncestorStateOfType<_MommaAppState>()?._refresh();
  }

  @override
  State<MommaApp> createState() => _MommaAppState();
}

class _MommaAppState extends State<MommaApp> {
  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final settings = SettingsService.instance;
    return MaterialApp(
      title: 'Momma',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(AppColors.light, Brightness.light),
      darkTheme: buildAppTheme(AppColors.dark, Brightness.dark),
      themeMode: settings.themeMode,
      locale: Locale(settings.language),
      supportedLocales: const [Locale('en'), Locale('ar')],
      // هدول بيقلبوا الاتجاه لليمين تلقائيًا لما اللغة تكون عربي.
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => WebFrame(child: child!),
      home: const SplashScreen(),
    );
  }
}
