import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'ai_models_screen.dart';

const _bg = Color(0xFF05070D);
const _cyan = Color(0xFF00D9FF);
const _muted = Color(0xFF9B96A8);

class StorageDataScreen extends StatefulWidget {
  const StorageDataScreen({super.key});
  @override
  State<StorageDataScreen> createState() => _StorageDataScreenState();
}

class _StorageDataScreenState extends State<StorageDataScreen> {
  bool _exporting = false;

  void _notice(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: const Color(0xFF29223D),
    ));
  }

  Future<void> _exportAccountData() async {
    if (_exporting) return;
    setState(() => _exporting = true);
    final client = Supabase.instance.client;
    final user = client.auth.currentUser;
    if (user == null) {
      setState(() => _exporting = false);
      _notice('Please sign in again.');
      return;
    }
    try {
      final jobs = await client.from('jobs').select().eq('user_id', user.id);
      final projects = await client.from('projects').select().eq('user_id', user.id);
      final memories = await client.from('memories').select().eq('user_id', user.id);
      final ids = jobs.map((row) => row['id']).whereType<String>().toList();
      final messages = ids.isEmpty ? <Map<String, dynamic>>[] : await client.from('messages').select().inFilter('job_id', ids);
      final notifications = ids.isEmpty ? <Map<String, dynamic>>[] : await client.from('notifications').select().inFilter('job_id', ids);
      final requests = ids.isEmpty ? <Map<String, dynamic>>[] : await client.from('secrets_requests').select().inFilter('job_id', ids);
      final data = {
        'exported_at': DateTime.now().toUtc().toIso8601String(),
        'account': {'id': user.id, 'email': user.email, 'metadata': user.userMetadata},
        'jobs': jobs,
        'messages': messages,
        'notifications': notifications,
        'secrets_requests': requests,
        'projects': projects,
        'memories': memories,
      };
      await Share.share(const JsonEncoder.withIndent('  ').convert(data), subject: 'MjkAI account data export');
      if (mounted) _notice('Account data export prepared.');
    } catch (error) {
      _notice('Account export failed: $error');
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _bg,
    appBar: AppBar(
      backgroundColor: _bg,
      elevation: 0,
      leading: IconButton(
        onPressed: () => Navigator.maybePop(context),
        icon: const Icon(Icons.arrow_back, color: Colors.white),
      ),
      title: const Text('Storage & Data', style: TextStyle(color: Colors.white)),
    ),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text('Storage & Data', style: TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          const Text('Manage your MjkAI account data and local AI models.',
            style: TextStyle(color: _muted, fontSize: 12)),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF101018),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFF33294A)),
            ),
            child: const Row(children: [
              Icon(Icons.cloud_done_outlined, color: _cyan, size: 28),
              SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Account data', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                SizedBox(height: 4),
                Text('Your jobs, saved messages, projects and memories are stored in your MjkAI account.',
                  style: TextStyle(color: _muted, fontSize: 11, height: 1.4)),
              ])),
            ]),
          ),
          const SizedBox(height: 16),
          _action(
            Icons.psychology_outlined,
            'Manage AI Models',
            'View available and local AI models',
            () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AiModelsScreen())),
          ),
          const SizedBox(height: 10),
          _action(
            Icons.ios_share,
            'Export Account Data',
            'Share a JSON copy of your saved account data',
            _exporting ? null : _exportAccountData,
            busy: _exporting,
          ),
          const SizedBox(height: 18),
          const Text('Device storage usage and local cache cleanup are not exposed by the current cross-platform storage layer, so this screen does not show guessed storage totals or offer a fake clear-cache action.',
            style: TextStyle(color: _muted, fontSize: 11, height: 1.5)),
        ],
      ),
    ),
  );

  Widget _action(IconData icon, String title, String subtitle, VoidCallback? onTap, {bool busy = false}) =>
      Container(
        decoration: BoxDecoration(
          color: const Color(0xFF101018),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF33294A)),
        ),
        child: ListTile(
          onTap: onTap,
          leading: Icon(icon, color: _cyan),
          title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
          subtitle: Text(subtitle, style: const TextStyle(color: _muted, fontSize: 10)),
          trailing: busy
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: _cyan))
              : const Icon(Icons.chevron_right, color: _muted),
        ),
      );
}
