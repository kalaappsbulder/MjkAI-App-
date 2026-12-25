import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'mjkai_logo.dart';
import 'pin_lock_screen.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});
  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _fullName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hidePassword = true;
  bool _creatingAccount = false;
  bool _busy = false;
  bool _resetBusy = false;
  String? _error;

  @override
  void dispose() {
    _fullName.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _continueToChat() async {
    final email = _email.text.trim();
    final password = _password.text;
    if (email.isEmpty || password.length < 6 || (_creatingAccount && _fullName.text.trim().isEmpty)) {
      setState(() => _error = 'Enter your name, a valid email and a password (at least 6 characters).');
      return;
    }
    setState(() { _busy = true; _error = null; });
    try {
      final auth = Supabase.instance.client.auth;
      if (_creatingAccount) {
        final result = await auth.signUp(email: email, password: password, data: {'full_name': _fullName.text.trim()});
        if (result.session == null) {
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Account created. Check your email to confirm, then sign in.')));
          if (mounted) setState(() => _creatingAccount = false);
        } else if (mounted) {
          Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const PinLockScreen()));
        }
      } else {
        await auth.signInWithPassword(email: email, password: password);
        if (mounted) Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const PinLockScreen()));
      }
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not connect. Please try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signInWithGoogle() async {
    if (_busy) return;
    setState(() { _busy = true; _error = null; });
    try {
      final redirectTo = kIsWeb ? Uri.base.origin : 'com.mjkai.app://login-callback';
      await Supabase.instance.client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: redirectTo,
      );
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Google sign-in could not start. Check the Supabase Google provider settings.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const cyan = Color(0xFFF5C85C);
    const violet = Color(0xFFB8841E);
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [Color(0xFF000000), Color(0xFF090909), Color(0xFF000000)],
          ),
        ),
        child: Stack(children: [
          Positioned(top: -100, left: -90, child: _glow(240, violet.withValues(alpha: .18))),
          Positioned(bottom: -110, right: -100, child: _glow(260, cyan.withValues(alpha: .13))),
          SafeArea(child: Center(child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 24),
            child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 18),
                const Center(child: MjkAiLogo(size: 116, borderRadius: 18)),
                const SizedBox(height: 7),
                const Text('YOUR PERSONAL AI', textAlign: TextAlign.center,
                  style: TextStyle(color: cyan, fontSize: 10, letterSpacing: 3, fontWeight: FontWeight.w600)),
                const SizedBox(height: 48),
                Text(_creatingAccount ? 'Create your account' : 'Welcome back', style: const TextStyle(color: Colors.white, fontSize: 29, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(_creatingAccount ? 'Set up your MjkAI profile.' : 'Sign in to your MjkAI account.', style: const TextStyle(color: Color(0xFF9BA8BE), fontSize: 14)),
                const SizedBox(height: 30),
                if (_creatingAccount) ...[
                  _fieldLabel('Full name'),
                  const SizedBox(height: 9),
                  _input(_fullName, 'Your full name', Icons.person_outline_rounded),
                  const SizedBox(height: 20),
                ],
                _fieldLabel('Email address'),
                const SizedBox(height: 9),
                _input(_email, 'name@example.com', Icons.mail_outline_rounded),
                const SizedBox(height: 20),
                _fieldLabel('Password'),
                const SizedBox(height: 9),
                Container(
                  decoration: _fieldDecoration(),
                  child: TextField(controller: _password, obscureText: _hidePassword,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.lock_outline_rounded, color: Color(0xFF9AA9C2)),
                      suffixIcon: IconButton(onPressed: () => setState(() => _hidePassword = !_hidePassword),
                        icon: Icon(_hidePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: const Color(0xFF9AA9C2))),
                      hintText: 'Enter your password', hintStyle: const TextStyle(color: Color(0xFF74829B)),
                      border: InputBorder.none, contentPadding: const EdgeInsets.symmetric(vertical: 17),
                    )),
                ),
                const SizedBox(height: 12),
                Align(alignment: Alignment.centerRight, child: TextButton(
                  onPressed: (_busy || _resetBusy) ? null : () async {
                    final email = _email.text.trim();
                    if (email.isEmpty) { setState(() => _error = 'Enter your email first.'); return; }
                    setState(() { _resetBusy = true; _error = null; });
                    try {
                      await Supabase.instance.client.auth.resetPasswordForEmail(email, redirectTo: kIsWeb ? Uri.base.origin : 'com.mjkai.app://login-callback');
                      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password reset email sent.')));
                    } on AuthException catch (e) { if (mounted) setState(() => _error = e.message); }
                    catch (_) { if (mounted) setState(() => _error = 'Password reset could not start. Check your connection.'); }
                    finally { if (mounted) setState(() => _resetBusy = false); }
                  },
                  child: const Text('Forgot password?', style: TextStyle(color: cyan, fontSize: 12, fontWeight: FontWeight.w600)),
                )),
                if (_error != null) Padding(padding: const EdgeInsets.only(bottom: 14), child: Text(_error!, style: const TextStyle(color: Color(0xFFFF7B86), fontSize: 12))),
                const SizedBox(height: 26),
                _gradientButton(_busy ? 'PLEASE WAIT...' : (_creatingAccount ? 'CREATE ACCOUNT' : 'SIGN IN'), [const Color(0xFFF5C85C), const Color(0xFFD99F2B), const Color(0xFFB8841E)], _busy ? null : _continueToChat),
                const SizedBox(height: 15),
                Center(child: TextButton(
                  onPressed: _busy ? null : () => setState(() { _creatingAccount = !_creatingAccount; _error = null; }),
                  child: Text.rich(TextSpan(children: [
                    TextSpan(text: _creatingAccount ? 'Already have an account? ' : "Don't have an account? ", style: const TextStyle(color: Color(0xFF9BA8BE))),
                    TextSpan(text: _creatingAccount ? 'Sign in' : 'Create an account', style: const TextStyle(color: cyan, fontWeight: FontWeight.w700)),
                  ])),
                )),
                const SizedBox(height: 17),
                Row(children: const [Expanded(child: Divider(color: Color(0xFF35405A))), Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14), child: Text('OR', style: TextStyle(color: Color(0xFF8794AB), fontSize: 11))),
                  Expanded(child: Divider(color: Color(0xFF35405A)))]),
                const SizedBox(height: 19),
                _googleButton(_busy ? null : _signInWithGoogle, loading: _busy),
                const SizedBox(height: 28),
                const Text('PRIVATE. PERSONAL. YOURS.', textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF697790), fontSize: 11)),
              ],
            )),
          ))),
        ]),
      ),
    );
  }

  Widget _fieldLabel(String text) => Text(text, style: const TextStyle(color: Color(0xFFDCE4F4), fontSize: 13, fontWeight: FontWeight.w600));
  Widget _input(TextEditingController c, String hint, IconData icon) => Container(
    decoration: _fieldDecoration(),
    child: TextField(controller: c, keyboardType: TextInputType.emailAddress, style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(prefixIcon: Icon(icon, color: const Color(0xFF9AA9C2)), hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF74829B)), border: InputBorder.none, contentPadding: const EdgeInsets.symmetric(vertical: 17))),
  );
  BoxDecoration _fieldDecoration() => BoxDecoration(
    color: const Color(0xFF101010), borderRadius: BorderRadius.circular(15),
    border: Border.all(color: const Color(0xFF5A4722)),
    boxShadow: [BoxShadow(color: const Color(0xFFF5C85C).withValues(alpha: .08), blurRadius: 18, offset: const Offset(0, 7))],
  );
  Widget _gradientButton(String label, List<Color> colors, VoidCallback? action) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        gradient: LinearGradient(colors: colors),
        boxShadow: [BoxShadow(color: colors.last.withValues(alpha: .28), blurRadius: 18, offset: const Offset(0, 7))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: action,
          borderRadius: BorderRadius.circular(15),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 17),
            child: Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (action == null) const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
                  if (action == null) const SizedBox(width: 10),
                  Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _googleButton(VoidCallback? action, {bool loading = false}) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      elevation: 5,
      shadowColor: const Color(0xFF5D7DCE).withValues(alpha: .25),
      child: InkWell(
        onTap: action,
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 15),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (loading) const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF202638)))
              else SizedBox(width: 23, height: 23, child: CustomPaint(painter: _GoogleGMark())),
              const SizedBox(width: 13),
              Text(loading ? 'Connecting to Google...' : 'Continue with Google', style: const TextStyle(color: Color(0xFF202638), fontWeight: FontWeight.w700, fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _glow(double size, Color color) => Container(width: size, height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [BoxShadow(color: color, blurRadius: 90, spreadRadius: 30)]));
}

class _GoogleGMark extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final segments = <(Color, double, double)>[
      (const Color(0xFF4285F4), -0.45, 1.45),
      (const Color(0xFF34A853), 1.05, 1.35),
      (const Color(0xFFFBBC05), 2.35, 1.05),
      (const Color(0xFFEA4335), 3.35, 1.35),
    ];
    for (final s in segments) {
      final p = Paint()..color = s.$1..style = PaintingStyle.stroke..strokeWidth = size.width * .19..strokeCap = StrokeCap.butt;
      canvas.drawArc(rect.deflate(size.width * .11), s.$2, s.$3, false, p);
    }
    final blue = Paint()..color = const Color(0xFF4285F4)..strokeWidth = size.width * .19..strokeCap = StrokeCap.butt;
    canvas.drawLine(Offset(size.width*.52, size.height*.5), Offset(size.width*.96, size.height*.5), blue);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
