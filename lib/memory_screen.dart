import 'package:flutter/material.dart';

const _memoryBg = Color(0xFF050509);
const _memoryCyan = Color(0xFF00D9FF);
const _memoryViolet = Color(0xFF965CFF);

class MemoryScreen extends StatefulWidget {
  const MemoryScreen({super.key});
  @override
  State<MemoryScreen> createState() => _MemoryScreenState();
}

class _MemoryScreenState extends State<MemoryScreen> {
  bool _memoryEnabled = true;
  String _search = '';
  String? _expanded = 'recent';

  void _notice(String message) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message), backgroundColor: const Color(0xFF29223D), behavior: SnackBarBehavior.floating));

  @override
  Widget build(BuildContext context) {
    final categories = [
      ('personal', Icons.person_outline_rounded, 'Personal Details', 'Your preferences, interests and style'),
      ('projects', Icons.track_changes_rounded, 'Projects & Goals', 'Your goals and important projects'),
      ('notes', Icons.description_outlined, 'Important Notes', 'Key notes and reminders'),
    ];
    return Scaffold(
      backgroundColor: _memoryBg,
      appBar: AppBar(
        backgroundColor: _memoryBg, foregroundColor: Colors.white, elevation: 0,
        title: const Text('MEMORY', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
        actions: [IconButton(tooltip: 'Memory settings', onPressed: () => _notice('Memory settings will be available with memory storage integration.'), icon: const Icon(Icons.settings_outlined))],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: [Color(0xFF101B2B), Color(0xFF10101D), Color(0xFF1B102B)]),
              border: Border.all(color: const Color(0xFF414078))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(width: 66, height: 66, decoration: BoxDecoration(
                  shape: BoxShape.circle, color: const Color(0xFF111B35),
                  boxShadow: [BoxShadow(color: _memoryCyan.withValues(alpha: .18), blurRadius: 22)]),
                  child: const Icon(Icons.psychology_alt_rounded, color: _memoryCyan, size: 39)),
                const SizedBox(width: 14),
                const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Your Memory', style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w800)),
                  SizedBox(height: 5),
                  Text('What MJKAI remembers to help you', style: TextStyle(color: Color(0xFFA5ABC0), fontSize: 12)),
                ])),
              ]),
              const SizedBox(height: 15),
              const Divider(color: Color(0xFF34334D)),
              Row(children: [
                const Icon(Icons.storage_rounded, color: _memoryCyan, size: 24),
                const SizedBox(width: 11),
                const Expanded(child: Text('Memory', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold))),
                Text(_memoryEnabled ? 'ON' : 'OFF', style: TextStyle(color: _memoryEnabled ? _memoryCyan : const Color(0xFFA5ABC0), fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(width: 5),
                Switch(
                  value: _memoryEnabled,
                  activeThumbColor: Colors.white,
                  activeTrackColor: _memoryCyan,
                  inactiveThumbColor: Colors.white,
                  inactiveTrackColor: const Color(0xFF55566A),
                  onChanged: (value) => setState(() => _memoryEnabled = value),
                ),
              ]),
            ]),
          ),
          const SizedBox(height: 17),
          for (final item in categories) ...[
            _MemoryCategory(
              icon: item.$2, title: item.$3, subtitle: item.$4,
              expanded: _expanded == item.$1,
              onTap: () => setState(() => _expanded = _expanded == item.$1 ? null : item.$1),
            ),
            const SizedBox(height: 10),
          ],
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: const Color(0xFF101321), borderRadius: BorderRadius.circular(19),
              border: Border.all(color: const Color(0xFF514078))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.history_rounded, color: _memoryViolet, size: 24),
                const SizedBox(width: 10),
                const Expanded(child: Text('Recent Memories', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold))),
                TextButton(onPressed: () => _notice('Saved memory history will appear here after storage integration.'), child: const Text('View All')),
              ]),
              const Divider(color: Color(0xFF30304A)),
              Text(_search.isEmpty ? 'Your recent saved memories will appear here.' : 'No matching saved memories yet.',
                style: const TextStyle(color: Color(0xFFA5ABC0), fontSize: 12)),
            ]),
          ),
          const SizedBox(height: 13),
          TextField(
            style: const TextStyle(color: Colors.white, fontSize: 13),
            onChanged: (value) => setState(() => _search = value),
            decoration: InputDecoration(
              hintText: 'Search memories...', hintStyle: const TextStyle(color: Color(0xFF858BA3)),
              prefixIcon: const Icon(Icons.search, color: Color(0xFFA5ABC0)),
              filled: true, fillColor: const Color(0xFF101321),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: const BorderSide(color: Color(0xFF414078))),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: const BorderSide(color: _memoryCyan)),
            ),
          ),
          const SizedBox(height: 13),
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              gradient: const LinearGradient(colors: [_memoryCyan, Color(0xFF526BFF), _memoryViolet])),
            padding: const EdgeInsets.all(1.5),
            child: ElevatedButton.icon(
              onPressed: () => _notice('Memory management controls will be connected to persistent storage.'),
              icon: const Icon(Icons.shield_outlined),
              label: const Text('Manage Memories'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF111321), foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(52), elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28))),
            ),
          ),
          const SizedBox(height: 12),
          const Text('You control what MJKAI remembers.', textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xFF858BA3), fontSize: 11)),
        ],
      ),
    );
  }
}

class _MemoryCategory extends StatelessWidget {
  const _MemoryCategory({required this.icon, required this.title, required this.subtitle,
    required this.expanded, required this.onTap});
  final IconData icon;
  final String title, subtitle;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xFF101321),
    borderRadius: BorderRadius.circular(18),
    child: InkWell(
      onTap: onTap, borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFF30304A))),
        child: Column(children: [
          Row(children: [
            Container(width: 48, height: 48,
              decoration: BoxDecoration(color: const Color(0xFF111B35), borderRadius: BorderRadius.circular(15)),
              child: Icon(icon, color: _memoryCyan, size: 26)),
            const SizedBox(width: 13),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(subtitle, style: const TextStyle(color: Color(0xFFA5ABC0), fontSize: 11)),
            ])),
            Icon(expanded ? Icons.expand_less_rounded : Icons.chevron_right_rounded, color: Colors.white, size: 23),
          ]),
          if (expanded) ...[
            const Divider(color: Color(0xFF30304A), height: 22),
            const Align(alignment: Alignment.centerLeft,
              child: Text('Saved information in this category will appear here when memory storage is connected.',
                style: TextStyle(color: Color(0xFFA5ABC0), fontSize: 11, height: 1.45))),
          ],
        ]),
      ),
    ),
  );
}
