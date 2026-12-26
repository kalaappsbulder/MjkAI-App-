import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'privacy_security_screen.dart';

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
  final List<Map<String, dynamic>> _memories = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _memoryEnabled = Supabase.instance.client.auth.currentUser?.userMetadata?['memory_enabled'] as bool? ?? true;
    if (_memoryEnabled) { _loadMemories(); } else { _loading = false; }
  }

  Future<void> _setMemoryEnabled(bool value) async {
    setState(() => _memoryEnabled = value);
    try {
      await Supabase.instance.client.auth.updateUser(UserAttributes(data: {'memory_enabled': value}));
      if (value) { await _loadMemories(); } else { setState(() => _memories.clear()); }
    } catch (_) {
      if (mounted) _notice('Memory preference could not be saved.');
    }
  }

  Future<void> _loadMemories() async {
    if (!_memoryEnabled) { if (mounted) setState(() { _memories.clear(); _loading = false; }); return; }
    try {
      final rows = await Supabase.instance.client.from('memories').select()
        .order('is_pinned', ascending: false).order('updated_at', ascending: false);
      if (mounted) setState(() { _memories
        ..clear()
        ..addAll((rows as List).cast<Map<String, dynamic>>()); _loading = false; });
    } catch (e) {
      if (mounted) setState(() => _loading = false);
      if (mounted) _notice('Could not load memories: $e');
    }
  }

  Future<void> _addMemory() async {
    if (!_memoryEnabled) { _notice('Turn on Memory before saving a new memory.'); return; }
    final title = TextEditingController();
    final content = TextEditingController();
    await showModalBottomSheet<void>(context: context, isScrollControlled: true, backgroundColor: const Color(0xFF111827),
      builder: (sheet) => Padding(padding: EdgeInsets.fromLTRB(18, 20, 18, MediaQuery.of(sheet).viewInsets.bottom + 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Save a memory', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 14),
          TextField(controller: title, style: const TextStyle(color: Colors.white), decoration: _memoryInput('Title')),
          const SizedBox(height: 10),
          TextField(controller: content, maxLines: 4, style: const TextStyle(color: Colors.white), decoration: _memoryInput('What should MJKAI remember?')),
          const SizedBox(height: 14),
          SizedBox(width: double.infinity, child: FilledButton(onPressed: () async {
            if (title.text.trim().isEmpty || content.text.trim().isEmpty) return;
            try {
              await Supabase.instance.client.from('memories').insert({'title': title.text.trim(), 'content': content.text.trim()});
              if (sheet.mounted) Navigator.pop(sheet);
              await _loadMemories();
            } catch (e) { if (mounted) _notice('Save failed: $e'); }
          }, child: const Text('Save memory'))),
        ])));
    title.dispose(); content.dispose();
  }

  InputDecoration _memoryInput(String hint) => InputDecoration(hintText: hint, hintStyle: const TextStyle(color: Color(0xFF858BA3)),
    filled: true, fillColor: const Color(0xFF0A101B), border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)));

  Future<void> _deleteMemory(String id) async {
    try { await Supabase.instance.client.from('memories').delete().eq('id', id); if (mounted) setState(() => _memories.removeWhere((m) => m['id'] == id)); }
    catch (e) { if (mounted) _notice('Delete failed: $e'); }
  }

  Future<void> _pinMemory(Map<String, dynamic> memory) async {
    final next = !(memory['is_pinned'] == true);
    try {
      await Supabase.instance.client.from('memories').update({'is_pinned': next, 'updated_at': DateTime.now().toUtc().toIso8601String()}).eq('id', memory['id']);
      if (mounted) setState(() => memory['is_pinned'] = next);
    } catch (e) { if (mounted) _notice('Update failed: $e'); }
  }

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
        actions: [IconButton(tooltip: 'Privacy settings', onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PrivacySecurityScreen())), icon: const Icon(Icons.settings_outlined))],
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
                  onChanged: _setMemoryEnabled,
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
                IconButton(onPressed: _addMemory, icon: const Icon(Icons.add_circle_outline, color: _memoryCyan)),
              ]),
              const Divider(color: Color(0xFF30304A)),
              if (_loading) const Center(child: Padding(padding: EdgeInsets.all(18), child: CircularProgressIndicator(color: _memoryCyan))),
              if (!_loading && _memories.where((m) => _search.isEmpty || ('${m['title']} ${m['content']}').toLowerCase().contains(_search.toLowerCase())).isEmpty)
                const Text('No saved memories yet. Tap + to add one.', style: TextStyle(color: Color(0xFFA5ABC0), fontSize: 12)),
              for (final memory in _memories.where((m) => _search.isEmpty || ('${m['title']} ${m['content']}').toLowerCase().contains(_search.toLowerCase())))
                Padding(padding: const EdgeInsets.symmetric(vertical: 7), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(memory['is_pinned'] == true ? Icons.push_pin : Icons.bookmark_outline, color: _memoryCyan, size: 17),
                  const SizedBox(width: 9),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(memory['title'] as String? ?? 'Memory', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12)),
                    const SizedBox(height: 3),
                    Text(memory['content'] as String? ?? '', maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFFA5ABC0), fontSize: 11)),
                  ])),
                  IconButton(visualDensity: VisualDensity.compact, onPressed: () => _pinMemory(memory), icon: Icon(memory['is_pinned'] == true ? Icons.push_pin : Icons.push_pin_outlined, color: _memoryViolet, size: 17)),
                  IconButton(visualDensity: VisualDensity.compact, onPressed: () => _deleteMemory(memory['id'] as String), icon: const Icon(Icons.delete_outline, color: Color(0xFFFF7B86), size: 17)),
                ])),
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
              onPressed: _addMemory,
              icon: const Icon(Icons.shield_outlined),
              label: const Text('Add a Memory'),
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
