import 'dart:async';
import 'package:flutter/material.dart';

/// Compact in-app MJKAI notification. Call MJKAINotification.show(context, ... )
/// when an app event arrives. It slides in and dismisses automatically.
class MJKAINotification {
  static OverlayEntry? _entry;
  static Timer? _timer;

  static void show(BuildContext context, {required String title, required String message,
    Duration duration = const Duration(seconds: 3), VoidCallback? onTap}) {
    _timer?.cancel();
    _entry?.remove();
    late OverlayEntry entry;
    entry = OverlayEntry(builder: (overlayContext) => _MJKAINotificationView(
      title: title, message: message, onTap: () {
        _remove();
        onTap?.call();
      },
    ));
    _entry = entry;
    Overlay.of(context, rootOverlay: true).insert(entry);
    _timer = Timer(duration, _remove);
  }

  static void _remove() {
    _timer?.cancel();
    _timer = null;
    _entry?.remove();
    _entry = null;
  }
}

class _MJKAINotificationView extends StatefulWidget {
  const _MJKAINotificationView({required this.title, required this.message, required this.onTap});
  final String title;
  final String message;
  final VoidCallback onTap;

  @override
  State<_MJKAINotificationView> createState() => _MJKAINotificationViewState();
}

class _MJKAINotificationViewState extends State<_MJKAINotificationView> with SingleTickerProviderStateMixin {
  late final AnimationController controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 260))..forward();
  late final Animation<Offset> slide = Tween<Offset>(begin: const Offset(0, -.8), end: Offset.zero)
    .animate(CurvedAnimation(parent: controller, curve: Curves.easeOutCubic));

  @override
  void dispose() { controller.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Positioned(
    top: MediaQuery.of(context).padding.top + 54, left: 14, right: 14,
    child: SlideTransition(position: slide, child: Material(
      color: Colors.transparent,
      child: InkWell(onTap: widget.onTap, borderRadius: BorderRadius.circular(12),
        child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(color: const Color(0xFF192236), borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFF526BFF).withValues(alpha: .85)),
            boxShadow: [BoxShadow(color: const Color(0xFF00D9FF).withValues(alpha: .10), blurRadius: 16)]),
          child: Row(children: [
            Container(width: 25, height: 25, decoration: BoxDecoration(color: const Color(0xFF080B12), borderRadius: BorderRadius.circular(7)),
              child: const Icon(Icons.memory_rounded, color: Color(0xFF00D9FF), size: 16)),
            const SizedBox(width: 8),
            const Text('MJKAI', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
            const SizedBox(width: 8),
            Expanded(child: Text(widget.title + ' · ' + widget.message, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Color(0xFFD4D9E5), fontSize: 11))),
            const SizedBox(width: 5),
            const Text('now', style: TextStyle(color: Color(0xFFA5B1C8), fontSize: 9)),
          ]),
        ),
      ),
    )),
  );
}
