import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'services/backend_api.dart';
import 'notifications_screen.dart';

const _bg = Color(0xFF030306);
const _panel = Color(0xFF101018);
const _cyan = Color(0xFF38D9FF);
const _muted = Color(0xFF9B96A8);
const _green = Color(0xFF36D69A);

class PluginInfo {
  const PluginInfo({required this.name, required this.slug, required this.description, required this.logoUrl, required this.categories});
  final String name, slug, description;
  final String? logoUrl;
  final List<String> categories;
  factory PluginInfo.fromJson(Map<String, dynamic> json) => PluginInfo(
    name: json['name'] as String? ?? 'Unknown app',
    slug: json['name_slug'] as String? ?? '',
    description: json['description'] as String? ?? '',
    logoUrl: json['img_src'] as String?,
    categories: (json['categories'] as List? ?? const []).map((e) => e.toString()).where((e) => e.isNotEmpty).toList(),
  );
}

class PluginsScreen extends StatefulWidget {
  const PluginsScreen({super.key});
  @override
  State<PluginsScreen> createState() => _PluginsScreenState();
}

class _PluginsScreenState extends State<PluginsScreen> with WidgetsBindingObserver {
  final _search = TextEditingController();
  List<PluginInfo> _apps = [];
  Map<String, List<Map<String, dynamic>>> _accounts = {};
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _search.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _loadAccounts();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final apps = await MjkAiBackend.instance.getIntegrationApps();
      if (!mounted) return;
      setState(() {
        _apps = apps.map(PluginInfo.fromJson).where((app) => app.slug.isNotEmpty).toList();
        _loading = false;
      });
      await _loadAccounts();
    } catch (error) {
      if (!mounted) return;
      setState(() { _loading = false; _error = error.toString(); });
    }
  }

  Future<void> _loadAccounts() async {
    try {
      final accounts = await MjkAiBackend.instance.getConnectedAccounts();
      final grouped = <String, List<Map<String, dynamic>>>{};
      for (final account in accounts) {
        final app = account['app'];
        final slug = app is Map ? app['name_slug']?.toString() ?? '' : '';
        if (slug.isNotEmpty) (grouped[slug] ??= []).add(account);
      }
      if (mounted) setState(() => _accounts = grouped);
    } catch (_) {
      // Keep the last confirmed account state visible if a refresh temporarily fails.
    }
  }

  List<String> get _categories {
    final values = <String>{};
    for (final app in _apps) { values.addAll(app.categories); }
    final result = values.toList()..sort();
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text.trim().toLowerCase();
    final filtered = query.isEmpty ? <PluginInfo>[] : _apps.where((app) =>
      app.name.toLowerCase().contains(query) ||
      app.description.toLowerCase().contains(query) ||
      app.categories.any((category) => category.toLowerCase().contains(query))).toList();

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg, elevation: 0, titleSpacing: 16,
        title: const Row(children: [
          Text('MK', style: TextStyle(color: _cyan, fontWeight: FontWeight.w900, fontSize: 23, letterSpacing: -2)),
          SizedBox(width: 9),
          Text('MJ KAI', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
        ]),
        actions: [
          IconButton(tooltip: 'Refresh integrations', onPressed: _load, icon: const Icon(Icons.refresh, color: Colors.white70)),
          IconButton(tooltip: 'Notifications', onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NotificationsScreen())), icon: const Icon(Icons.notifications_none_rounded, color: Colors.white70)),
        ],
      ),
      body: SafeArea(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Padding(padding: EdgeInsets.fromLTRB(20, 18, 20, 4),
          child: Text('Integrations', style: TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.bold))),
        const Padding(padding: EdgeInsets.fromLTRB(20, 0, 20, 18),
          child: Text('Connect your apps securely to MjkAI.', style: TextStyle(color: _muted, fontSize: 13))),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: TextField(
          controller: _search, style: const TextStyle(color: Colors.white), onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Search apps and categories...', hintStyle: const TextStyle(color: _muted),
            prefixIcon: const Icon(Icons.search, color: _muted), filled: true, fillColor: const Color(0xFF101827),
            contentPadding: const EdgeInsets.symmetric(vertical: 13),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFF263A55))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: _cyan)),
          ),
        )),
        const SizedBox(height: 14),
        Expanded(child: _loading
          ? const Center(child: CircularProgressIndicator(color: _cyan))
          : _error != null && _apps.isEmpty
            ? _ErrorState(message: _error!, onRetry: _load)
            : query.isNotEmpty
              ? ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 9),
                  itemBuilder: (context, index) => _AppTile(app: filtered[index], accounts: _accounts[filtered[index].slug] ?? const [], onChanged: _loadAccounts),
                )
              : _categories.isEmpty
                ? const Center(child: Text('No app categories were returned by Pipedream.', style: TextStyle(color: _muted)))
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.55),
                    itemCount: _categories.length,
                    itemBuilder: (context, index) {
                      final category = _categories[index];
                      final categoryApps = _apps.where((app) => app.categories.contains(category)).toList();
                      final connectedCount = categoryApps.where((app) => (_accounts[app.slug]?.isNotEmpty ?? false)).length;
                      return InkWell(
                        borderRadius: BorderRadius.circular(18),
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => PluginCategoryScreen(
                          category: category, apps: categoryApps, accounts: _accounts, onChanged: _loadAccounts,
                        ))),
                        child: Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFF20283B))),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                            Row(children: [const Icon(Icons.apps_rounded, color: _cyan, size: 22), const Spacer(), const Icon(Icons.arrow_forward_ios_rounded, color: _muted, size: 13)]),
                            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(category, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                              const SizedBox(height: 4),
                              Text('${categoryApps.length} apps  •  ${connectedCount} connected', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _muted, fontSize: 10)),
                            ]),
                          ]),
                        ),
                      );
                    },
                  ),
        ),
      ])),
    );
  }
}

class PluginCategoryScreen extends StatefulWidget {
  const PluginCategoryScreen({super.key, required this.category, required this.apps, required this.accounts, required this.onChanged});
  final String category;
  final List<PluginInfo> apps;
  final Map<String, List<Map<String, dynamic>>> accounts;
  final Future<void> Function() onChanged;
  @override
  State<PluginCategoryScreen> createState() => _PluginCategoryScreenState();
}

class _PluginCategoryScreenState extends State<PluginCategoryScreen> with WidgetsBindingObserver {
  final _search = TextEditingController();
  late Map<String, List<Map<String, dynamic>>> _accounts = Map.from(widget.accounts);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshAccounts();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _search.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshAccounts();
  }

  Future<void> _refreshAccounts() async {
    try {
      final rows = await MjkAiBackend.instance.getConnectedAccounts();
      final grouped = <String, List<Map<String, dynamic>>>{};
      for (final account in rows) {
        final app = account['app'];
        final slug = app is Map ? app['name_slug']?.toString() ?? '' : '';
        if (slug.isNotEmpty) (grouped[slug] ??= []).add(account);
      }
      if (mounted) setState(() => _accounts = grouped);
      await widget.onChanged();
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final query = _search.text.toLowerCase().trim();
    final apps = widget.apps.where((app) => query.isEmpty || app.name.toLowerCase().contains(query) || app.description.toLowerCase().contains(query)).toList();
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(backgroundColor: _bg, title: Text(widget.category, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
      body: SafeArea(child: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 12), child: TextField(
          controller: _search, onChanged: (_) => setState(() {}), style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(hintText: 'Search ${widget.category}...', hintStyle: const TextStyle(color: _muted),
            prefixIcon: const Icon(Icons.search, color: _muted), filled: true, fillColor: const Color(0xFF101827),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none)),
        )),
        Expanded(child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24), itemCount: apps.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) => _AppTile(app: apps[index], accounts: _accounts[apps[index].slug] ?? const [], onChanged: _refreshAccounts),
        )),
      ])),
    );
  }
}

class _AppTile extends StatefulWidget {
  const _AppTile({required this.app, required this.accounts, required this.onChanged});
  final PluginInfo app;
  final List<Map<String, dynamic>> accounts;
  final Future<void> Function() onChanged;
  @override
  State<_AppTile> createState() => _AppTileState();
}

class _AppTileState extends State<_AppTile> {
  bool _busy = false;

  Future<void> _connect() async {
    setState(() => _busy = true);
    try {
      final url = await MjkAiBackend.instance.createIntegrationConnectUrl(widget.app.slug);
      final opened = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      if (!opened && mounted) _message('Could not open the provider authorization page.');
    } catch (error) {
      if (mounted) _message(error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _disconnect(Map<String, dynamic> account) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF211B30),
        title: const Text('Disconnect account?', style: TextStyle(color: Colors.white)),
        content: Text('Remove ${widget.app.name} from your MjkAI connected accounts?', style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Disconnect', style: TextStyle(color: Colors.redAccent))),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _busy = true);
    try {
      await MjkAiBackend.instance.disconnectIntegration(account['id'].toString());
      await widget.onChanged();
      if (mounted) _message('Account disconnected.');
    } catch (error) {
      if (mounted) _message(error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value), backgroundColor: const Color(0xFF29223D)));
  }

  @override
  Widget build(BuildContext context) {
    final connected = widget.accounts.where((account) => account['dead'] != true).toList();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFF20283B))),
      child: Row(children: [
        Container(
          width: 48, height: 48,
          decoration: BoxDecoration(color: const Color(0xFF17233A), borderRadius: BorderRadius.circular(13)),
          clipBehavior: Clip.antiAlias,
          child: widget.app.logoUrl == null
            ? const Icon(Icons.extension_rounded, color: _cyan, size: 27)
            : Image.network(widget.app.logoUrl!, fit: BoxFit.contain, errorBuilder: (_, __, ___) => const Icon(Icons.extension_rounded, color: _cyan, size: 27)),
        ),
        const SizedBox(width: 13),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.app.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 4),
          Text(widget.app.description.isEmpty ? widget.app.slug : widget.app.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _muted, fontSize: 10, height: 1.3)),
          if (connected.isNotEmpty) ...[
            const SizedBox(height: 5),
            Text('${connected.length} account${connected.length == 1 ? '' : 's'} connected', style: const TextStyle(color: _green, fontSize: 10, fontWeight: FontWeight.w600)),
          ],
        ])),
        const SizedBox(width: 8),
        if (_busy)
          const SizedBox(width: 34, height: 34, child: CircularProgressIndicator(strokeWidth: 2, color: _cyan))
        else if (connected.isNotEmpty)
          PopupMenuButton<int>(
            tooltip: 'Manage connected accounts', color: const Color(0xFF211B30),
            icon: const Icon(Icons.more_vert, color: Colors.white70),
            itemBuilder: (_) => [for (var i = 0; i < connected.length; i++) PopupMenuItem(value: i, child: Text('Disconnect ${connected[i]['name'] ?? widget.app.name}', style: const TextStyle(color: Colors.white)))],
            onSelected: (index) => _disconnect(connected[index]),
          )
        else
          FilledButton(
            onPressed: _connect,
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFF175BD8), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10)),
            child: const Text('Connect', style: TextStyle(fontSize: 11)),
          ),
      ]),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Center(child: Padding(
    padding: const EdgeInsets.all(24),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.cloud_off_rounded, color: _muted, size: 38),
      const SizedBox(height: 12),
      const Text('Could not load integrations', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      Text(message, textAlign: TextAlign.center, style: const TextStyle(color: _muted, fontSize: 11)),
      const SizedBox(height: 16),
      FilledButton(onPressed: onRetry, child: const Text('Try again')),
    ]),
  ));
}
