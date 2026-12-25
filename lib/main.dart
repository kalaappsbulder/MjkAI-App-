import 'package:flutter/material.dart';
import 'splash_screen.dart';
import 'welcome_screen.dart';

void main() => runApp(const MjkAiApp());

class MjkAiApp extends StatelessWidget {
  const MjkAiApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'MJ KAI',
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(useMaterial3: true),
    home: MjkAiSplashScreen(
      onFinished: () {
        // Splash owns its animation; replace it with the welcome screen.
        navigatorKey.currentState?.pushReplacement(
          MaterialPageRoute(builder: (_) => const WelcomeScreen()),
        );
      },
    ),
    navigatorKey: navigatorKey,
  );
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
