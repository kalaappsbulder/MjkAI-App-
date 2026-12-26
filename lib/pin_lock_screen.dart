import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'chat_screen.dart';
import 'welcome_screen.dart';
import 'mjkai_logo.dart';

class PinLockScreen extends StatefulWidget {
  const PinLockScreen({super.key});
  @override
  State<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends State<PinLockScreen> {
  final LocalAuthentication _auth = LocalAuthentication();
  bool _busy = false;
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();
  String _message = 'Unlock MjkAI with your fingerprint or face';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (kIsWeb) {
        if (mounted) Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const ChatScreen()));
      } else {
        _removeLegacyPin();
        _unlock();
      }
    });
  }

  Future<void> _removeLegacyPin() async {
    try {
      await _secureStorage.delete(key: 'mjkai_local_unlock_pin');
    } catch (_) {
      // The old PIN is no longer consulted; cleanup is best-effort.
    }
  }

  Future<void> _unlock() async {
    if (_busy || !mounted) return;
    setState(() {
      _busy = true;
      _message = 'Waiting for device authentication…';
    });
    try {
      final supported = await _auth.isDeviceSupported();
      if (!supported) {
        if (mounted) {
          setState(() => _message =
              'This device does not support biometric or device authentication. Enable a screen lock in Android settings, then try again.');
        }
        return;
      }
      final authenticated = await _auth.authenticate(
        localizedReason: 'Authenticate to open your MjkAI account',
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
          useErrorDialogs: true,
        ),
      );
      if (!mounted) return;
      if (authenticated) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const ChatScreen()),
        );
      } else {
        setState(() => _message = 'Authentication was cancelled. Tap unlock to try again.');
      }
    } catch (_) {
      if (mounted) {
        setState(() => _message = 'Could not start device authentication. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signOut() async {
    await Supabase.instance.client.auth.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFF38D9FF);
    return Scaffold(
      backgroundColor: const Color(0xFF050509),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const MjkAiLogo(size: 82, borderRadius: 18),
                  const SizedBox(height: 22),
                  const Text('WELCOME BACK',
                    style: TextStyle(color: Colors.white, fontSize: 18,
                      fontWeight: FontWeight.w800, letterSpacing: 1.6)),
                  const SizedBox(height: 12),
                  const Icon(Icons.fingerprint_rounded, color: accent, size: 64),
                  const SizedBox(height: 12),
                  Text(_message, textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70, fontSize: 13)),
                  const SizedBox(height: 26),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _busy ? null : _unlock,
                      icon: _busy
                        ? const SizedBox(width: 18, height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.fingerprint_rounded),
                      label: Text(_busy ? 'Authenticating…' : 'Unlock with device security'),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF12334A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _signOut,
                    child: const Text('Sign out', style: TextStyle(color: Colors.white54)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
