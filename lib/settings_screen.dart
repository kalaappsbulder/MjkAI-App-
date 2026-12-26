import 'dart:async';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'notifications_screen.dart';
import 'privacy_security_screen.dart';
import 'sync_devices_screen.dart';
import 'storage_data_screen.dart';
import 'about_mjkai_screen.dart';
import 'help_support_screen.dart';

const _bg = Color(0xFF030306);
const _cyan = Color(0xFF38D9FF);
const _violet = Color(0xFF9B68FF);
const _muted = Color(0xFF9B96A8);

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool notifications = true;
  String language = 'English';
  String engine = 'Automatic Selection';
  String voice = 'MJKAI Natural';
  String response = 'Balanced';

  @override
  void initState() {
    super.initState();
    final metadata = Supabase.instance.client.auth.currentUser?.userMetadata ?? {};
    notifications = metadata['notifications_enabled'] as bool? ?? true;
    language = metadata['assistant_language'] as String? ?? 'Roman Urdu';
    engine = metadata['default_ai_engine'] as String? ?? 'Automatic Selection';
    voice = metadata['assistant_voice'] as String? ?? 'MJKAI Natural';
    response = metadata['response_style'] as String? ?? 'Balanced';
  }

  Future<void> _saveSetting(String key, dynamic value) async {
    try {
      final data = <String, dynamic>{key: value};
      if (key == 'assistant_language') data['response_language'] = value;
      await Supabase.instance.client.auth.updateUser(UserAttributes(data: data));
    } catch (_) {
      if (mounted) notice('Could not save this setting.');
    }
  }

  void choose(String title, String current, List<String> options, ValueChanged<String> save) {
    showModalBottomSheet<void>(context: context, backgroundColor: const Color(0xFF171522),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(child: Padding(padding: const EdgeInsets.all(18), child: Column(mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          ...options.map((v) => RadioListTile<String>(value: v, groupValue: current, activeColor: _cyan,
            title: Text(v, style: const TextStyle(color: Colors.white)), onChanged: (x) { if (x != null) { save(x); Navigator.pop(ctx); } })),
        ]))));
  }

  void notice(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(text), backgroundColor: const Color(0xFF29223D), behavior: SnackBarBehavior.floating));

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _bg,
    appBar: AppBar(backgroundColor: _bg, elevation: 0, titleSpacing: 8,
      leading: IconButton(onPressed: () => Navigator.maybePop(context), icon: const Icon(Icons.arrow_back_rounded, color: Colors.white)),
      title: const Row(children: [
        Text('MK', style: TextStyle(color: _cyan, fontWeight: FontWeight.w900, fontSize: 22, letterSpacing: -2)),
        SizedBox(width: 9), Text('MJ KAI', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1)),
      ])),
    body: SafeArea(child: ListView(padding: const EdgeInsets.fromLTRB(18, 10, 18, 28), children: [
      const Text('Settings', style: TextStyle(color: Colors.white, fontSize: 29, fontWeight: FontWeight.bold)),
      const SizedBox(height: 5),
      const Text('Your assistant. Your preferences.', style: TextStyle(color: _muted, fontSize: 13)),
      const SizedBox(height: 22),
      _section('GENERAL', [
        _tile(Icons.language_rounded, 'App Language', 'Choose your preferred language', language,
          () => choose('App Language', language, ['Roman Urdu', 'English'], (v) { setState(() => language = v); unawaited(_saveSetting('assistant_language', v)); })),
        _tile(Icons.notifications_none_rounded, 'Notifications', 'In-app alerts and activity updates', notifications ? 'On' : 'Off',
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsScreen()))),
        _tile(Icons.shield_outlined, 'Privacy & Security', 'Permissions and account protection', 'Manage',
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacySecurityScreen()))),
      ]),
      const SizedBox(height: 18),
      _section('AI PREFERENCES', [
        _tile(Icons.psychology_alt_outlined, 'Default AI Engine', 'Choose how MJKAI selects models', engine,
          () => choose('Default AI Engine', engine, ['Automatic Selection', 'Local AI First', 'Cloud AI First'], (v) { setState(() => engine = v); unawaited(_saveSetting('default_ai_engine', v)); })),
        _tile(Icons.graphic_eq_rounded, 'Voice & Speech', 'Assistant voice and speech settings', voice,
          () => choose('Assistant Voice', voice, ['MJKAI Natural', 'Calm', 'Energetic'], (v) { setState(() => voice = v); unawaited(_saveSetting('assistant_voice', v)); })),
        _tile(Icons.chat_bubble_outline_rounded, 'Response Style', 'Choose answer length and detail', response,
          () => choose('Response Style', response, ['Concise', 'Balanced', 'Detailed'], (v) { setState(() => response = v); unawaited(_saveSetting('response_style', v)); })),
      ]),
      const SizedBox(height: 18),
      _section('APP & DATA', [
        _tile(Icons.devices_other_rounded, 'Sync & Devices', 'Manage connected devices', 'Open',
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SyncDevicesScreen()))),
        _tile(Icons.storage_rounded, 'Storage & Data', 'Cache, downloads and data usage', 'Manage',
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StorageDataScreen()))),
        _tile(Icons.info_outline_rounded, 'About MJKAI', 'Version and app information', 'About',
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AboutMjkAiScreen()))),
      ]),
      const SizedBox(height: 18),
      _section('SUPPORT', [
        _tile(Icons.help_outline_rounded, 'Help & Support', 'Guides and problem reports', 'Help',
          () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpSupportScreen()))),
      ]),
      const SizedBox(height: 18),
      Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(
        color: const Color(0xFF101018), borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF34264D))),
        child: const Row(children: [
          Icon(Icons.lock_outline_rounded, color: _violet, size: 20), SizedBox(width: 11),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('MJKAI Appearance', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            SizedBox(height: 3), Text('The selected black theme is fixed and cannot be changed here.', style: TextStyle(color: _muted, fontSize: 11)),
          ])),
          Text('LOCKED', style: TextStyle(color: _violet, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: .8)),
        ])),
      const SizedBox(height: 22),
      const Center(child: Text('MJKAI  •  YOUR PERSONAL AI', style: TextStyle(color: Color(0xFF6F687D), fontSize: 10, letterSpacing: 1.2))),
    ])),
  );

  Widget _section(String title, List<Widget> children) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Padding(padding: const EdgeInsets.only(left: 4, bottom: 10), child: Text(title,
      style: const TextStyle(color: Color(0xFFB9A4E9), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2))),
    Container(decoration: BoxDecoration(
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
        colors: [Color(0xFF171522), Color(0xFF0C0C13), Color(0xFF11101A)]),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0xFF33294A)),
      boxShadow: const [BoxShadow(color: Color(0x553D2B67), blurRadius: 17, offset: Offset(0, 7)),
        BoxShadow(color: Color(0xAA000000), blurRadius: 5, offset: Offset(0, -2))]),
      child: Column(children: [
        for (int i = 0; i < children.length; i++) ...[
          children[i],
          if (i != children.length - 1) const Padding(padding: EdgeInsets.only(left: 56), child: Divider(height: 1, color: Color(0xFF282438))),
        ],
      ])),
  ]);

  Widget _tile(IconData icon, String title, String subtitle, String value, VoidCallback onTap) => InkWell(
    onTap: onTap, borderRadius: BorderRadius.circular(17),
    child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15), child: Row(children: [
      Container(width: 39, height: 39, decoration: BoxDecoration(
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [Color(0xFF243B5C), Color(0xFF20152F)]),
        borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF435477)),
        boxShadow: const [BoxShadow(color: Color(0x552E77A8), blurRadius: 9, offset: Offset(0, 3))]),
        child: Icon(icon, color: _cyan, size: 20)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 3), Text(subtitle, style: const TextStyle(color: _muted, fontSize: 10)),
      ])),
      if (value == 'On' || value == 'Off') Switch.adaptive(value: notifications, activeColor: _cyan,
        onChanged: (v) { setState(() => notifications = v); unawaited(_saveSetting('notifications_enabled', v)); })
      else Text(value, style: const TextStyle(color: Color(0xFFB9A4E9), fontSize: 10, fontWeight: FontWeight.w600)),
      const SizedBox(width: 3), const Icon(Icons.chevron_right_rounded, color: Color(0xFF777187), size: 19),
    ])),
  );
}
