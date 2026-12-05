// WHAT THIS FILE DOES
// App entry point. Starts Calm Kaba, sets the light/dark themes,
// and lists every page (route) the app can open. The first launch starts
// at the disclaimer, then "Who are you?" (welcome.dart).

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'theme/design_system.dart';
import 'main_screen.dart';
import 'homepage.dart';
import 'coping_techniques.dart';
import 'symptom_list.dart';
import 'detection_instant.dart';
import 'detection_log.dart';
import 'coping_techniques/grounding_technique.dart';
import 'coping_techniques/breathing_regulation.dart';
import 'coping_techniques/box_breathing.dart';
import 'coping_techniques/cognitive_reframing.dart';
import 'disclaimer.dart';
import 'services/navigation_observer.dart';
import 'services/profile.dart';
import 'settings.dart';
import 'welcome.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  await Profile.load();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: AppTheme.themeModeNotifier,
      builder: (context, themeMode, child) {
        return MaterialApp(
          title: 'Calm Kaba',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeMode,
          debugShowCheckedModeBanner: false,
          navigatorObservers: [detectionRouteObserver],
          initialRoute: '/',
          routes: {
            // First launch (no profile yet) starts at the disclaimer.
            '/': (context) => Profile.role == null
                ? const DisclaimerPage(firstLaunch: true)
                : const MainScreen(),
            '/home': (context) => const HomePage(),
            '/copingTechniques': (context) =>
                const CopingTechniquesPage(isBottomNav: false),
            '/symptomList': (context) =>
                const SymptomListPage(isBottomNav: false),
            '/detectionInstant': (context) => const DetectionInstantPage(),
            '/detectionLog': (context) => const DetectionLogPage(),
            '/groundingTechnique': (context) => const GroundingTechniquePage(),
            '/breathingRegulation': (context) =>
                const BreathingRegulationPage(),
            '/boxBreathing': (context) => const BoxBreathingPage(),
            '/cognitiveReframing': (context) => const CognitiveReframingPage(),
            '/disclaimer': (context) => const DisclaimerPage(),
            '/setup': (context) => const ProfileSetupPage(),
            '/settings': (context) => const SettingsPage(),
          },
        );
      },
    );
  }
}
