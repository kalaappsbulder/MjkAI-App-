import 'package:flutter/material.dart';

const _bg = Color(0xFF030306);
const _panel = Color(0xFF101018);
const _cyan = Color(0xFF38D9FF);
const _violet = Color(0xFF9B68FF);
const _muted = Color(0xFF9B96A8);

class PluginInfo {
  const PluginInfo(this.name, this.description, this.icon, this.category);
  final String name, description, category;
  final IconData icon;
}

const _plugins = <PluginInfo>[
  PluginInfo('GitHub', 'Repositories, code and project workflows', Icons.code_rounded, 'Development'),
  PluginInfo('Google Drive', 'Access and manage your cloud files', Icons.cloud_outlined, 'Productivity'),
  PluginInfo('Web Search', 'Search and research across the web', Icons.language_rounded, 'Tools'),
  PluginInfo('Automation', 'Automate tasks and workflows', Icons.account_tree_outlined, 'Tools'),
];

class PluginsScreen extends StatefulWidget {
  const PluginsScreen({super.key});
  @override
  State<PluginsScreen> createState() => _PluginsScreenState();
}

class _PluginsScreenState extends State<PluginsScreen> {
  final _search = TextEditingController();
  final Set<String> _connected = <String>{};
  String _category = 'All';

  @override
  void dispose() { _search.dispose(); super.dispose(); }

  void _connect(PluginInfo plugin) {
    // UI prototype: real OAuth/account authorization is a separate integration.
    setState(() => _connected.add(plugin.name));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('${plugin.name} marked connected in this prototype. Account authorization is not yet integrated.'),
      backgroundColor: const Color(0xFF29223D), behavior: SnackBarBehavior.floating));
  }

  void _pluginMenu(PluginInfo plugin) {
    showModalBottomSheet<void>(context: context, backgroundColor: const Color(0xFF211B30),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
        ListTile(leading: const Icon(Icons.settings_outlined, color: _cyan), title: const Text('Manage', style: TextStyle(color: Colors.white)),
          onTap: () { Navigator.pop(ctx); _details(plugin); }),
        ListTile(leading: const Icon(Icons.shield_outlined, color: _cyan), title: const Text('Permissions', style: TextStyle(color: Colors.white)),
          onTap: () { Navigator.pop(ctx); _details(plugin); }),
        ListTile(leading: const Icon(Icons.link_off_rounded, color: Colors.redAccent), title: const Text('Disconnect', style: TextStyle(color: Colors.redAccent)),
          onTap: () { Navigator.pop(ctx); setState(() => _connected.remove(plugin.name)); }),
      ])));
  }

  void _details(PluginInfo plugin) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => PluginDetailsScreen(
      plugin: plugin, initiallyConnected: _connected.contains(plugin.name),
      onDisconnect: () { setState(() => _connected.remove(plugin.name)); })));
  }

  @override
  Widget build(BuildContext context) {
    final visible = _plugins.where((p) =>
      (_category == 'All' || p.category == _category) &&
      (p.name.toLowerCase().contains(_search.text.toLowerCase()) ||
       p.description.toLowerCase().contains(_search.text.toLowerCase()))).toList();
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(backgroundColor: _bg, elevation: 0, titleSpacing: 16,
        title: const Row(children: [
          Text('MK', style: TextStyle(color: _cyan, fontWeight: FontWeight.w900, fontSize: 23, letterSpacing: -2)),
          SizedBox(width: 9),
          Text('MJ KAI', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
        ]),
        actions: [IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none_rounded, color: Colors.white70))]),
      body: SafeArea(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Padding(padding: EdgeInsets.fromLTRB(20, 18, 20, 4),
          child: Text('Plugins', style: TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.bold))),
        const Padding(padding: EdgeInsets.fromLTRB(20, 0, 20, 18),
          child: Text('Connect services to extend what MJKAI can do.', style: TextStyle(color: _muted, fontSize: 13))),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: TextField(controller: _search,
          style: const TextStyle(color: Colors.white), onChanged: (_) => setState(() {}),
          decoration: InputDecoration(hintText: 'Search plugins...', hintStyle: const TextStyle(color: _muted),
            prefixIcon: const Icon(Icons.search, color: _muted), filled: true, fillColor: const Color(0xFF101827),
            contentPadding: const EdgeInsets.symmetric(vertical: 13),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFF263A55))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: _cyan))))),
        const SizedBox(height: 14),
        SizedBox(height: 38, child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16),
          children: ['All', 'Productivity', 'Development', 'Tools'].map((c) => Padding(padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(label: Text(c), selected: _category == c, onSelected: (_) => setState(() => _category = c),
              selectedColor: const Color(0xFF087FA8), backgroundColor: const Color(0xFF101827),
              labelStyle: TextStyle(color: _category == c ? Colors.white : const Color(0xFFD5D9E6)),
              side: BorderSide(color: _category == c ? _cyan : const Color(0xFF263A55))))).toList())),
        const SizedBox(height: 12),
        Expanded(child: ListView.separated(padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
          itemCount: visible.length, separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final p = visible[i]; final connected = _connected.contains(p.name);
            return InkWell(onTap: () => _details(p), borderRadius: BorderRadius.circular(18),
              child: Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(
                color: _panel, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFF20283B))),
                child: Row(children: [
                  Container(width: 48, height: 48, decoration: BoxDecoration(color: const Color(0xFF122846), borderRadius: BorderRadius.circular(13)),
                    child: Icon(p.icon, color: _cyan, size: 27)),
                  const SizedBox(width: 13),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 4),
                    Text(p.description, style: const TextStyle(color: _muted, fontSize: 11, height: 1.35)),
                  ])),
                  const SizedBox(width: 8),
                  if (connected) Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.check_circle, color: Color(0xFF36D69A), size: 15),
                    const SizedBox(width: 4),
                    const Text('Connected', style: TextStyle(color: Color(0xFF36D69A), fontSize: 11, fontWeight: FontWeight.w600)),
                    PopupMenuButton<String>(color: const Color(0xFF211B30), icon: const Icon(Icons.more_vert, color: Colors.white70),
                      onSelected: (v) { if (v == 'Disconnect') setState(() => _connected.remove(p.name)); else _details(p); },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'Manage', child: Text('Manage', style: TextStyle(color: Colors.white))),
                        PopupMenuItem(value: 'Permissions', child: Text('Permissions', style: TextStyle(color: Colors.white))),
                        PopupMenuItem(value: 'Disconnect', child: Text('Disconnect', style: TextStyle(color: Colors.redAccent))),
                      ]),
                  ]) else FilledButton.icon(onPressed: () => _connect(p), icon: const Icon(Icons.add, size: 17),
                    label: const Text('Connect'), style: FilledButton.styleFrom(backgroundColor: const Color(0xFF175BD8),
                      foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10))),
                ])));
          })),
      ])),
    );
  }
}

class PluginDetailsScreen extends StatefulWidget {
  const PluginDetailsScreen({super.key, required this.plugin, required this.initiallyConnected, required this.onDisconnect});
  final PluginInfo plugin;
  final bool initiallyConnected;
  final VoidCallback onDisconnect;
  @override
  State<PluginDetailsScreen> createState() => _PluginDetailsScreenState();
}

class _PluginDetailsScreenState extends State<PluginDetailsScreen> {
  late bool connected = widget.initiallyConnected;
  @override
  Widget build(BuildContext context) => Scaffold(backgroundColor: _bg,
    appBar: AppBar(backgroundColor: _bg, title: const Text('Plugin details', style: TextStyle(color: Colors.white))),
    body: SafeArea(child: ListView(padding: const EdgeInsets.all(20), children: [
      Center(child: Column(children: [
        Container(width: 78, height: 78, decoration: BoxDecoration(color: const Color(0xFF122846), borderRadius: BorderRadius.circular(22)),
          child: Icon(widget.plugin.icon, color: _cyan, size: 42)),
        const SizedBox(height: 13),
        Text(widget.plugin.name, style: const TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(connected ? 'Connected' : 'Not connected', style: TextStyle(color: connected ? const Color(0xFF36D69A) : _muted)),
        const SizedBox(height: 8),
        Text(widget.plugin.description, textAlign: TextAlign.center, style: const TextStyle(color: _muted)),
      ])),
      const SizedBox(height: 28),
      const Text('Connection permissions', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
      const SizedBox(height: 12),
      for (final permission in ['Access service account after authorization', 'Use approved data for your requests', 'Ask before sensitive actions'])
        ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.shield_outlined, color: _cyan),
          title: Text(permission, style: const TextStyle(color: Colors.white70, fontSize: 13))),
      const SizedBox(height: 18),
      if (connected) OutlinedButton.icon(onPressed: () { setState(() => connected = false); widget.onDisconnect(); },
        icon: const Icon(Icons.link_off), label: const Text('Disconnect'), style: OutlinedButton.styleFrom(foregroundColor: Colors.redAccent))
      else FilledButton.icon(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Real account authorization is not yet integrated.'), backgroundColor: Color(0xFF29223D))),
        icon: const Icon(Icons.add), label: const Text('Connect')),
      const SizedBox(height: 10),
      const Text('Prototype screen: real OAuth sign-in, account linking and provider permission scopes still need integration.',
        textAlign: TextAlign.center, style: TextStyle(color: _muted, fontSize: 11)),
    ])));
}
