import 'package:flutter/material.dart';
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
  static const _pinKey = 'mjkai_local_unlock_pin';
  static const _storage = FlutterSecureStorage();
  String _entered = '';
  String? _savedPin;
  String? _firstEntry;
  String _message = 'Create a 4-digit local PIN';
  bool _loading = true;
  bool _confirming = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _loadPin();
  }

  Future<void> _loadPin() async {
    try {
      final pin = await _storage.read(key: _pinKey);
      if (!mounted) return;
      setState(() {
        _savedPin = pin;
        _message = pin == null ? 'Create a 4-digit local PIN' : 'Enter your PIN to unlock MjkAI';
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() { _loading = false; _message = 'Secure storage is unavailable on this device.'; });
    }
  }

  void _tap(String key) {
    if (_loading || _busy) return;
    setState(() {
      if (key == 'CLR') {
        _entered = '';
      } else if (key == 'DEL') {
        if (_entered.isNotEmpty) _entered = _entered.substring(0, _entered.length - 1);
      } else if (_entered.length < 4) {
        _entered += key;
      }
    });
    if (_entered.length == 4) _verifyOrSave();
  }

  Future<void> _verifyOrSave() async {
    final value = _entered;
    setState(() => _busy = true);
    try {
      if (_savedPin == null) {
        if (!_confirming) {
          _firstEntry = value;
          setState(() { _entered = ''; _confirming = true; _message = 'Confirm your 4-digit PIN'; });
          return;
        }
        if (value != _firstEntry) {
          setState(() { _entered = ''; _firstEntry = null; _confirming = false; _message = 'PINs did not match. Create a new PIN.'; });
          return;
        }
        await _storage.write(key: _pinKey, value: value);
        _savedPin = value;
      } else if (value != _savedPin) {
        setState(() { _entered = ''; _message = 'Incorrect PIN. Try again.'; });
        return;
      }
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const ChatScreen()));
    } catch (_) {
      if (mounted) setState(() { _entered = ''; _message = 'Could not save or verify PIN. Check device secure storage.'; });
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
    const gold = Color(0xFFF5C85C);
    const surface = Color(0xFF101014);
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(child: Center(child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(padding: const EdgeInsets.all(24), child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const MjkAiLogo(size: 82, borderRadius: 18),
            const SizedBox(height: 18),
            const Text('MJ KAI', style: TextStyle(color: gold, fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: 2)),
            const SizedBox(height: 10),
            Text(_message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 24),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(4, (i) => Container(
              width: 15, height: 15, margin: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(shape: BoxShape.circle,
                color: i < _entered.length ? gold : Colors.transparent,
                border: Border.all(color: gold.withValues(alpha: .75), width: 1.5)),
            ))),
            const SizedBox(height: 28),
            if (_loading || _busy) const Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator(color: gold))
            else GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.45,
              children: List.generate(12, (index) {
                const keys = ['1','2','3','4','5','6','7','8','9','CLR','0','DEL'];
                final key = keys[index];
                return InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => _tap(key),
                  child: Container(
                    decoration: BoxDecoration(
                      color: surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFF59451F)),
                    ),
                    child: Center(child: Text(key, style: TextStyle(
                      color: key == 'CLR' || key == 'DEL' ? gold : Colors.white,
                      fontSize: key.length > 1 ? 12 : 20,
                      fontWeight: FontWeight.w700,
                    ))),
                  ),
                );
              }),
            ),
            const SizedBox(height: 22),
            TextButton(onPressed: _signOut, child: const Text('Forgot PIN? Sign out', style: TextStyle(color: Colors.white54, fontSize: 12))),
          ],
        )),
      ))),
    );
  }
}
