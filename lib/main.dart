import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'splash_screen.dart';
import 'welcome_screen.dart';
import 'chat_screen.dart';
import 'pin_lock_screen.dart';

const supabaseUrl = 'https://wvenonpabtkddqktnvgd.supabase.co';
const supabasePublishableKey = 'sb_publishable_V80psEZ30Xe-WBa_Z4yt7A_2TRgeLg0';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, publishableKey: supabasePublishableKey);
  runApp(const MjkAiApp());
}

class MjkAiApp extends StatelessWidget {
  const MjkAiApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'MJ KAI',
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(useMaterial3: true),
    home: MjkAiSplashScreen(
      onFinished: () {
        navigatorKey.currentState?.pushReplacement(
          MaterialPageRoute(builder: (_) => const AuthGate()),
        );
      },
    ),
    navigatorKey: navigatorKey,
  );
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Supabase.instance.client.auth;
    return StreamBuilder<AuthState>(
      stream: auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session = snapshot.data?.session ?? auth.currentSession;
        return session == null ? const WelcomeScreen() : const PinLockScreen();
      },
    );
  }
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
