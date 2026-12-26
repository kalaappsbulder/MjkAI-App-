import 'package:flutter/material.dart';
import 'mjkai_logo.dart';

/// MjkAI cinematic splash screen.
///
/// The parent app owns navigation and should provide [onFinished].
/// Uses the original MjkAI logo supplied with the project.
class MjkAiSplashScreen extends StatefulWidget {
  const MjkAiSplashScreen({
    super.key,
    this.onFinished,
    this.duration = const Duration(milliseconds: 4500),
  });

  final VoidCallback? onFinished;
  final Duration duration;

  @override
  State<MjkAiSplashScreen> createState() => _MjkAiSplashScreenState();
}

class _MjkAiSplashScreenState extends State<MjkAiSplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _logoController;
  late final AnimationController _textController;
  late final AnimationController _glowController;
  late final Animation<double> _drop;
  late final Animation<double> _logoScale;
  late final Animation<double> _nameFade;
  late final Animation<double> _taglineFade;
  bool _finished = false;

  static const _cyan = Color(0xFF00D9FF);

  @override
  void initState() {
    super.initState();

    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1250),
    );
    _drop = CurvedAnimation(
      parent: _logoController,
      curve: Curves.bounceOut,
    );
    _logoScale = Tween<double>(begin: 0.72, end: 1).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeOutBack),
    );

    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _nameFade = CurvedAnimation(
      parent: _textController,
      curve: const Interval(0, 0.65, curve: Curves.easeOut),
    );
    _taglineFade = CurvedAnimation(
      parent: _textController,
      curve: const Interval(0.4, 1, curve: Curves.easeOut),
    );

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    _playSequence();
  }

  void _finishNow() {
    if (!mounted || _finished) return;
    _finished = true;
    widget.onFinished?.call();
  }

  Future<void> _playSequence() async {
    await Future<void>.delayed(const Duration(milliseconds: 650));
    if (!mounted || _finished) return;
    await _logoController.forward();
    if (!mounted || _finished) return;
    _glowController.forward();
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (!mounted || _finished) return;
    await _textController.forward();
    final remaining = widget.duration - const Duration(milliseconds: 3300);
    if (remaining > Duration.zero) {
      await Future<void>.delayed(remaining);
    }
    if (!mounted || _finished) return;
    _finished = true;
    widget.onFinished?.call();
  }

  @override
  void dispose() {
    _logoController.dispose();
    _textController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SizedBox.expand(
        child: AnimatedBuilder(
          animation: Listenable.merge([
            _logoController,
            _textController,
            _glowController,
          ]),
          builder: (context, _) {
            final glow = _glowController.value;
            return Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  top: 54,
                  child: Opacity(
                    opacity: 0.0,
                    child: Text(
                      'MJ KAI PRESENTS',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.35),
                        fontSize: 9,
                        letterSpacing: 3.2,
                      ),
                    ),
                  ),
                ),
                Transform.translate(
                  offset: Offset(0, -260 * (1 - _drop.value)),
                  child: Transform.scale(
                    scale: _logoScale.value,
                    child: Container(
                      width: 116,
                      height: 116,
                      decoration: BoxDecoration(
                        color: const Color(0xFF080D12),
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(
                          color: _cyan.withValues(alpha: 0.35 + glow * 0.65),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: _cyan.withValues(alpha: glow * 0.24),
                            blurRadius: 30 + glow * 18,
                            spreadRadius: glow * 3,
                          ),
                        ],
                      ),
                      child: const MjkAiLogo(size: 116, borderRadius: 24),
                    ),
                  ),
                ),
                Positioned(
                  top: MediaQuery.sizeOf(context).height / 2 + 91,
                  child: Opacity(
                    opacity: _nameFade.value,
                    child: Column(
                      children: [
                        const Text(
                          'MJ KAI',
                          style: TextStyle(
                            color: Color(0xFFF4F7FF),
                            fontSize: 29,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 5.5,
                          ),
                        ),
                        const SizedBox(height: 9),
                        Opacity(
                          opacity: _taglineFade.value,
                          child: const Text(
                            'YOUR PERSONAL AI',
                            style: TextStyle(
                              color: _cyan,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 22,
                  right: 22,
                  bottom: 20,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Opacity(
                        opacity: _taglineFade.value * 0.45,
                        child: const Text(
                          'INTELLIGENCE. WITHOUT LIMITS.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            letterSpacing: 2.2,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _finishNow,
                        child: const Text(
                          'SKIP',
                          style: TextStyle(
                            color: _cyan,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
