import 'widgets/mjkai_toast_notification.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'services/backend_api.dart';

const _bg = Color(0xFF030306);
const _cyan = Color(0xFF38D9FF);
const _violet = Color(0xFF9B68FF);
const _muted = Color(0xFF9B96A8);

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool push = true, task = true, response = true, running = true,
      downloads = true, signIn = true, permissions = true;

  @override
  void initState() {
    super.initState();
    final data = Supabase.instance.client.auth.currentUser?.userMetadata ?? {};
    push = data['notify_push'] as bool? ?? true;
    task = data['notify_task_completed'] as bool? ?? true;
    response = data['notify_ai_response'] as bool? ?? true;
    running = data['notify_running_tasks'] as bool? ?? true;
    downloads = data['notify_downloads'] as bool? ?? true;
    signIn = data['notify_sign_in'] as bool? ?? true;
    permissions = data['notify_permission_changes'] as bool? ?? true;
  }

  Future<void> _saveNotification(String key, bool value) async {
    try {
      await Supabase.instance.client.auth.updateUser(UserAttributes(data: {key: value}));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Notification preference could not be saved.')));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _bg,
    appBar: AppBar(backgroundColor: _bg, elevation: 0, titleSpacing: 8,
      leading: IconButton(onPressed: () => Navigator.maybePop(context),
        icon: const Icon(Icons.arrow_back_rounded, color: Colors.white)),
      title: const Row(children: [
        Text('MK', style: TextStyle(color: _cyan, fontWeight: FontWeight.w900, fontSize: 22, letterSpacing: -2)),
        SizedBox(width: 9), Text('MJ KAI', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1)),
      ])),
    body: SafeArea(child: ListView(padding: const EdgeInsets.fromLTRB(18, 10, 18, 28), children: [
      const Text('Notifications & Activity', style: TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.bold)),
      const SizedBox(height: 5),
      const Text('Stay updated with your MJKAI activities.', style: TextStyle(color: _muted, fontSize: 13)),
      const SizedBox(height: 20),
      OutlinedButton.icon(
        onPressed: () => MJKAINotification.show(context,
          title: 'Task completed', message: 'Tap to view result.'),
        icon: const Icon(Icons.notifications_active_outlined, color: _cyan, size: 18),
        label: const Text('Preview mini notification', style: TextStyle(color: Colors.white, fontSize: 12)),
        style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFF435477)),
          padding: const EdgeInsets.symmetric(vertical: 11), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
      ),

      _group('GENERAL', [
        _switchTile(Icons.notifications_active_outlined, 'Push Notifications', 'Receive important alerts and updates', push, (v) { setState(() => push = v); _saveNotification('notify_push', v); }, _cyan),
      ]),
      const SizedBox(height: 18),
      _group('AI ACTIVITY ALERTS', [
        _switchTile(Icons.check_circle_outline, 'Task Completed', 'Get notified when tasks are finished', task, (v) { setState(() => task = v); _saveNotification('notify_task_completed', v); }, const Color(0xFF00D9A6)),
        _switchTile(Icons.chat_bubble_outline, 'AI Response Ready', 'Get notified when AI has a response', response, (v) { setState(() => response = v); _saveNotification('notify_ai_response', v); }, _violet),
      ]),
      const SizedBox(height: 18),
      _group('BACKGROUND TASKS', [
        _switchTile(Icons.sync_rounded, 'Running Tasks', 'Updates on background activities', running, (v) { setState(() => running = v); _saveNotification('notify_running_tasks', v); }, _cyan),
        _switchTile(Icons.download_outlined, 'Download Progress', 'Track model and file downloads', downloads, (v) { setState(() => downloads = v); _saveNotification('notify_downloads', v); }, _violet),
      ]),
      const SizedBox(height: 18),
      _group('SECURITY ALERTS', [
        _switchTile(Icons.shield_outlined, 'New Sign-in', 'Alert when a new device signs in', signIn, (v) { setState(() => signIn = v); _saveNotification('notify_sign_in', v); }, _cyan),
        _switchTile(Icons.gpp_maybe_outlined, 'Permission Changes', 'Get notified about permission updates', permissions, (v) { setState(() => permissions = v); _saveNotification('notify_permission_changes', v); }, _violet),
      ]),
      const SizedBox(height: 18),
      Container(padding: const EdgeInsets.all(16), decoration: _decoration(), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Row(children: [Icon(Icons.history_rounded, color: _cyan), SizedBox(width: 9),
          Text('Latest Activity', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15))]),
        const SizedBox(height: 14),
        FutureBuilder<List<Map<String, dynamic>>>(
          future: MjkAiBackend.instance.getNotifications(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) return const Padding(
              padding: EdgeInsets.all(12), child: Center(child: CircularProgressIndicator(color: _cyan)));
            if (snapshot.hasError) return Text('Could not load activity: ${snapshot.error}',
              style: const TextStyle(color: _muted, fontSize: 11));
            final items = snapshot.data ?? const <Map<String, dynamic>>[];
            if (items.isEmpty) return const Text('No new notifications yet.',
              style: TextStyle(color: _muted, fontSize: 11));
            return Column(children: [
              for (int i = 0; i < items.length; i++) ...[
                _activity(
                  items[i]['type'] == 'completed' ? Icons.check_circle_outline :
                    items[i]['type'] == 'failed' ? Icons.error_outline : Icons.notifications_outlined,
                  items[i]['title'] as String? ?? 'MJKAI update',
                  items[i]['body'] as String? ?? '',
                  items[i]['type'] == 'completed' ? const Color(0xFF00D9A6) :
                    items[i]['type'] == 'failed' ? const Color(0xFFFF7188) : _cyan),
                if (i != items.length - 1) const Divider(color: Color(0xFF282438), height: 18),
              ],
            ]);
          },
        ),
      ])),
      const SizedBox(height: 22),
      const Center(child: Text('MJKAI  •  YOUR PERSONAL AI', style: TextStyle(color: Color(0xFF6F687D), fontSize: 10, letterSpacing: 1.2))),
    ])),
  );

  BoxDecoration _decoration() => BoxDecoration(
    gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
      colors: [Color(0xFF171522), Color(0xFF0C0C13), Color(0xFF11101A)]),
    borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFF33294A)),
    boxShadow: const [BoxShadow(color: Color(0x553D2B67), blurRadius: 17, offset: Offset(0, 7))]);

  Widget _group(String title, List<Widget> children) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Padding(padding: const EdgeInsets.only(left: 4, bottom: 10), child: Text(title,
      style: const TextStyle(color: Color(0xFFB9A4E9), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2))),
    Container(decoration: _decoration(), child: Column(children: [
      for (int i = 0; i < children.length; i++) ...[
        children[i],
        if (i != children.length - 1) const Padding(padding: EdgeInsets.only(left: 56), child: Divider(height: 1, color: Color(0xFF282438))),
      ],
    ])),
  ]);

  Widget _switchTile(IconData icon, String title, String subtitle, bool value, ValueChanged<bool> onChanged, Color color) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    child: Row(children: [
      Container(width: 39, height: 39, decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF243B5C), Color(0xFF20152F)]),
        borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF435477))),
        child: Icon(icon, color: color, size: 20)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 3), Text(subtitle, style: const TextStyle(color: _muted, fontSize: 10)),
      ])),
      Switch.adaptive(value: value, activeColor: _cyan, onChanged: onChanged),
    ]),
  );

  Widget _activity(IconData icon, String title, String subtitle, Color color) => Row(children: [
    Icon(icon, color: color, size: 22), const SizedBox(width: 12),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
      const SizedBox(height: 3), Text(subtitle, style: const TextStyle(color: _muted, fontSize: 10)),
    ])),
    const Icon(Icons.circle, color: Color(0xFF00D9A6), size: 8),
  ]);
}
