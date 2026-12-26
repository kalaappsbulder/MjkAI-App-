import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:share_plus/share_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'sync_devices_screen.dart';
import 'welcome_screen.dart';

const _bg = Color(0xFF030306);
const _cyan = Color(0xFF38D9FF);
const _violet = Color(0xFF9B68FF);
const _muted = Color(0xFF9B96A8);

class PrivacySecurityScreen extends StatefulWidget {
  const PrivacySecurityScreen({super.key});
  @override
  State<PrivacySecurityScreen> createState() => _PrivacySecurityScreenState();
}

class _PrivacySecurityScreenState extends State<PrivacySecurityScreen> {
  bool memory = true, analytics = false, dataSharing = false;

  @override
  void initState() {
    super.initState();
    final metadata = Supabase.instance.client.auth.currentUser?.userMetadata ?? {};
    memory = metadata['memory_enabled'] as bool? ?? true;
    analytics = metadata['analytics_enabled'] as bool? ?? false;
    dataSharing = metadata['data_sharing_enabled'] as bool? ?? false;
  }

  Future<void> _savePrivacy(String key, bool value) async {
    try {
      await Supabase.instance.client.auth.updateUser(UserAttributes(data: {key: value}));
    } catch (_) {
      if (mounted) notice('Privacy preference could not be saved.');
    }
  }

  Future<void> _verifyBiometrics() async {
    try {
      final auth = LocalAuthentication();
      if (!await auth.isDeviceSupported()) { notice('Set up a secure screen lock in device settings first.'); return; }
      final ok = await auth.authenticate(
        localizedReason: 'Verify your identity for MjkAI',
        options: const AuthenticationOptions(biometricOnly: false, stickyAuth: true),
      );
      if (mounted) notice(ok ? 'Device authentication successful.' : 'Authentication cancelled.');
    } catch (_) {
      if (mounted) notice('Device authentication could not start.');
    }
  }

  Future<void> _changePassword() async {
    final password = TextEditingController();
    final confirm = TextEditingController();
    final result = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF171522),
      title: const Text('Change password', style: TextStyle(color: Colors.white)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: password, obscureText: true, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'New password')),
        TextField(controller: confirm, obscureText: true, style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Confirm password')),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        TextButton(onPressed: () => Navigator.pop(ctx, password.text == confirm.text && password.text.length >= 8 ? password.text : ''), child: const Text('Save')),
      ],
    ));
    if (result != null && result.isNotEmpty) {
      try {
        await Supabase.instance.client.auth.updateUser(UserAttributes(password: result));
        if (mounted) notice('Password updated.');
      } catch (error) {
        if (mounted) notice('Password update failed: $error');
      }
    } else if (result == '') {
      notice('Passwords must match and contain at least 8 characters.');
    }
    password.dispose();
    confirm.dispose();
  }

  Future<void> _exportAccountData() async {
    final client = Supabase.instance.client;
    final user = client.auth.currentUser;
    if (user == null) return;
    try {
      final jobs = await client.from('jobs').select().eq('user_id', user.id);
      final projects = await client.from('projects').select().eq('user_id', user.id);
      final memories = await client.from('memories').select().eq('user_id', user.id);
      final ids = jobs.map((row) => row['id']).whereType<String>().toList();
      final messages = ids.isEmpty ? <Map<String, dynamic>>[] : await client.from('messages').select().inFilter('job_id', ids);
      final notifications = ids.isEmpty ? <Map<String, dynamic>>[] : await client.from('notifications').select().inFilter('job_id', ids);
      final requests = ids.isEmpty ? <Map<String, dynamic>>[] : await client.from('secrets_requests').select().inFilter('job_id', ids);
      final data = {'exported_at': DateTime.now().toUtc().toIso8601String(), 'account': {'id': user.id, 'email': user.email, 'metadata': user.userMetadata}, 'jobs': jobs, 'messages': messages, 'notifications': notifications, 'secrets_requests': requests, 'projects': projects, 'memories': memories};
      await Share.share(const JsonEncoder.withIndent('  ').convert(data), subject: 'MjkAI account data export');
    } catch (error) {
      if (mounted) notice('Export failed: $error');
    }
  }

  Future<void> _signOutAllDevices() async {
    final confirmed = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF171522),
      title: const Text('Sign out all devices?', style: TextStyle(color: Colors.white)),
      content: const Text('This ends all active sessions for this account.', style: TextStyle(color: _muted)),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')), TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sign out', style: TextStyle(color: Colors.redAccent)))],
    ));
    if (confirmed != true) return;
    try {
      await Supabase.instance.client.auth.signOut(scope: SignOutScope.global);
    } catch (error) {
      if (mounted) notice('Could not sign out all devices: $error');
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const WelcomeScreen()), (route) => false);
  }

  void notice(String value) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(value), backgroundColor: const Color(0xFF29223D), behavior: SnackBarBehavior.floating));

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
      const Text('Privacy & Security', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
      const SizedBox(height: 5),
      const Text('Your account, your data, your control.', style: TextStyle(color: _muted, fontSize: 13)),
      const SizedBox(height: 6),
      const Text('Your privacy choices are saved to your MjkAI account.', style: TextStyle(color: _muted, fontSize: 10)),
      const SizedBox(height: 20),
      Container(padding: const EdgeInsets.all(16), decoration: _decoration(), child: const Row(children: [
        Icon(Icons.shield_outlined, color: Color(0xFF00D9A6), size: 28), SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Security settings', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          SizedBox(height: 3), Text('Review your account protection options.', style: TextStyle(color: _muted, fontSize: 11)),
        ])),
      ])),
      const SizedBox(height: 20),
      _heading('ACCOUNT SECURITY'),
      _panel([
        _action(Icons.fingerprint, 'Biometric Security', 'Fingerprint or face unlock', _verifyBiometrics),
        _action(Icons.key_outlined, 'Password & Login', 'Change your account password', _changePassword),
        _action(Icons.devices_outlined, 'Active Devices', 'Manage connected devices', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SyncDevicesScreen()))),
      ]),
      const SizedBox(height: 20),
      _heading('PRIVACY CONTROLS'),
      _panel([
        _switch(Icons.psychology_outlined, 'Personal Memory', 'Allow MJKAI to remember useful details', memory, (v) { setState(() => memory = v); unawaited(_savePrivacy('memory_enabled', v)); }),
        _switch(Icons.analytics_outlined, 'Usage Analytics', 'Share anonymous usage statistics', analytics, (v) { setState(() => analytics = v); unawaited(_savePrivacy('analytics_enabled', v)); }),
        _switch(Icons.share_outlined, 'Optional Data Sharing', 'Allow optional data sharing', dataSharing, (v) { setState(() => dataSharing = v); unawaited(_savePrivacy('data_sharing_enabled', v)); }),
      ]),
      const SizedBox(height: 20),
      _heading('DATA MANAGEMENT'),
      _panel([
        _action(Icons.download_outlined, 'Export My Data', 'Download a copy of your account data', _exportAccountData),
        _action(Icons.logout, 'Sign Out All Devices', 'End all active sessions for this account', _signOutAllDevices),
      ]),
      const SizedBox(height: 22),
      const Center(child: Text('MJKAI  •  YOUR PERSONAL AI', style: TextStyle(color: Color(0xFF6F687D), fontSize: 10, letterSpacing: 1.2))),
    ])),
  );

  BoxDecoration _decoration() => BoxDecoration(
    gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
      colors: [Color(0xFF171522), Color(0xFF0C0C13), Color(0xFF11101A)]),
    borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFF33294A)),
    boxShadow: const [BoxShadow(color: Color(0x553D2B67), blurRadius: 17, offset: Offset(0, 7))]);

  Widget _heading(String value) => Padding(padding: const EdgeInsets.only(left: 4, bottom: 10),
    child: Text(value, style: const TextStyle(color: Color(0xFFB9A4E9), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2)));

  Widget _panel(List<Widget> children) => Container(decoration: _decoration(), child: Column(children: [
    for (int i = 0; i < children.length; i++) ...[
      children[i],
      if (i != children.length - 1) const Padding(padding: EdgeInsets.only(left: 56), child: Divider(height: 1, color: Color(0xFF282438))),
    ],
  ]));

  Widget _action(IconData icon, String title, String subtitle, VoidCallback onTap) => InkWell(
    onTap: onTap, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14), child: Row(children: [
      _icon(icon, _cyan), const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 3), Text(subtitle, style: const TextStyle(color: _muted, fontSize: 10)),
      ])),
      const Icon(Icons.chevron_right_rounded, color: Color(0xFF777187), size: 19),
    ])));

  Widget _switch(IconData icon, String title, String subtitle, bool value, ValueChanged<bool> onChanged) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11), child: Row(children: [
      _icon(icon, _violet), const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 3), Text(subtitle, style: const TextStyle(color: _muted, fontSize: 10)),
      ])),
      Switch.adaptive(value: value, activeColor: _cyan, onChanged: onChanged),
    ]));

  Widget _icon(IconData icon, Color color) => Container(width: 39, height: 39,
    decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF243B5C), Color(0xFF20152F)]),
      borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF435477))),
    child: Icon(icon, color: color, size: 20));

}
