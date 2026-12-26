import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:local_auth/local_auth.dart';
import 'package:share_plus/share_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'welcome_screen.dart';
import 'mjkai_logo.dart';
import 'settings_screen.dart';
import 'privacy_security_screen.dart';
import 'sync_devices_screen.dart';

const _profileBg = Color(0xFF050509);
const _profileCyan = Color(0xFF00D9FF);
const _profileViolet = Color(0xFF965CFF);

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _language = 'English';
  String _voice = 'Nova';
  String _textStyle = 'Balanced';
  bool _savingProfile = false;
  bool _savingAvatar = false;
  String? _avatarUrl;

  @override
  void initState() {
    super.initState();
    _loadAvatar();
    _loadProfilePreferences();
  }

  void _loadProfilePreferences() {
    final metadata = Supabase.instance.client.auth.currentUser?.userMetadata ?? {};
    setState(() {
      _language = metadata['assistant_language'] as String? ?? 'Roman Urdu';
      _voice = metadata['assistant_voice'] as String? ?? 'Nova';
      _textStyle = metadata['response_style'] as String? ?? 'Balanced';
    });
  }

  Future<void> _savePreference(String key, String value) async {
    try {
      final data = <String, dynamic>{key: value};
      if (key == 'assistant_language') data['response_language'] = value;
      await Supabase.instance.client.auth.updateUser(UserAttributes(data: data));
      if (mounted) _notice('Preference saved.');
    } catch (error) {
      if (mounted) _notice('Could not save preference: $error');
    }
  }

  Future<void> _exportAccountData() async {
    final client = Supabase.instance.client;
    final user = client.auth.currentUser;
    if (user == null) return;
    try {
      final jobs = await client.from('jobs').select().eq('user_id', user.id);
      final projects = await client.from('projects').select().eq('user_id', user.id);
      final memories = await client.from('memories').select().eq('user_id', user.id);
      final jobIds = jobs.map((row) => row['id']).whereType<String>().toList();
      final messages = jobIds.isEmpty ? <Map<String, dynamic>>[] :
          await client.from('messages').select().inFilter('job_id', jobIds);
      final notifications = jobIds.isEmpty ? <Map<String, dynamic>>[] :
          await client.from('notifications').select().inFilter('job_id', jobIds);
      final secretsRequests = jobIds.isEmpty ? <Map<String, dynamic>>[] :
          await client.from('secrets_requests').select().inFilter('job_id', jobIds);
      final export = <String, dynamic>{
        'exported_at': DateTime.now().toUtc().toIso8601String(),
        'account': {'id': user.id, 'email': user.email, 'metadata': user.userMetadata},
        'jobs': jobs,
        'messages': messages,
        'notifications': notifications,
        'secrets_requests': secretsRequests,
        'projects': projects,
        'memories': memories,
      };
      await Share.share(const JsonEncoder.withIndent('  ').convert(export), subject: 'MjkAI account data export');
    } catch (error) {
      if (mounted) _notice('Account export failed: $error');
    }
  }

  Future<void> _loadAvatar() async {
    final path = Supabase.instance.client.auth.currentUser?.userMetadata?['avatar_path'];
    if (path is! String || path.isEmpty) return;
    try {
      final url = await Supabase.instance.client.storage.from('avatars').createSignedUrl(path, 60 * 60 * 24 * 30);
      if (mounted) setState(() => _avatarUrl = url);
    } catch (_) {
      if (mounted) _notice('Profile photo could not be loaded.');
    }
  }

  Future<void> _changeAvatar() async {
    if (_savingAvatar) return;
    final picker = ImagePicker();
    final source = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFF111321),
      builder: (ctx) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
        ListTile(leading: const Icon(Icons.photo_library, color: _profileCyan), title: const Text('Choose from gallery', style: TextStyle(color: Colors.white)), onTap: () => Navigator.pop(ctx, 'gallery')),
        ListTile(leading: const Icon(Icons.camera_alt, color: _profileCyan), title: const Text('Take a photo', style: TextStyle(color: Colors.white)), onTap: () => Navigator.pop(ctx, 'camera')),
        if (_avatarUrl != null) ListTile(leading: const Icon(Icons.delete_outline, color: Colors.redAccent), title: const Text('Remove profile photo', style: TextStyle(color: Colors.white)), onTap: () => Navigator.pop(ctx, 'remove')),
      ])),
    );
    if (!mounted) return;
    if (source == null) return;
    if (source == 'remove') { await _removeAvatar(); return; }
    final picked = await picker.pickImage(
      source: source == 'camera' ? ImageSource.camera : ImageSource.gallery,
      imageQuality: 85, maxWidth: 1200, maxHeight: 1200,
    );
    if (picked == null || !mounted) return;
    setState(() => _savingAvatar = true);
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) throw StateError('Please sign in again.');
      final extension = picked.name.toLowerCase().endsWith('.png') ? 'png' : 'jpg';
      final path = '${user.id}/avatar_${DateTime.now().millisecondsSinceEpoch}.$extension';
      final bytes = await picked.readAsBytes();
      await Supabase.instance.client.storage.from('avatars').uploadBinary(
        path, bytes,
        fileOptions: FileOptions(upsert: false, contentType: extension == 'png' ? 'image/png' : 'image/jpeg'),
      );
      final previousPath = user.userMetadata?['avatar_path'];
      await Supabase.instance.client.auth.updateUser(UserAttributes(data: {'avatar_path': path}));
      if (previousPath is String && previousPath.isNotEmpty && previousPath != path) {
        try { await Supabase.instance.client.storage.from('avatars').remove([previousPath]); } catch (_) {}
      }
      final url = await Supabase.instance.client.storage.from('avatars').createSignedUrl(path, 60 * 60 * 24 * 30);
      if (mounted) { setState(() => _avatarUrl = url); _notice('Profile photo updated.'); }
    } catch (error) {
      if (mounted) _notice('Profile photo upload failed: $error');
    } finally {
      if (mounted) setState(() => _savingAvatar = false);
    }
  }

  Future<void> _removeAvatar() async {
    final user = Supabase.instance.client.auth.currentUser;
    final path = user?.userMetadata?['avatar_path'];
    if (user == null || path is! String || path.isEmpty) return;
    setState(() => _savingAvatar = true);
    try {
      await Supabase.instance.client.storage.from('avatars').remove([path]);
      await Supabase.instance.client.auth.updateUser(UserAttributes(data: {'avatar_path': null}));
      if (mounted) { setState(() => _avatarUrl = null); _notice('Profile photo removed.'); }
    } catch (error) {
      if (mounted) _notice('Could not remove profile photo: $error');
    } finally {
      if (mounted) setState(() => _savingAvatar = false);
    }
  }

  Future<void> _checkBiometrics() async {
    try {
      final auth = LocalAuthentication();
      final supported = await auth.isDeviceSupported();
      final biometrics = await auth.getAvailableBiometrics();
      if (!mounted) return;
      final methods = biometrics.map((item) => item.name).join(', ');
      _notice(supported
          ? (methods.isEmpty ? 'Device screen-lock authentication is available.' : 'Available on this device: $methods')
          : 'Set up fingerprint, face unlock, or a secure screen lock in Android settings.');
    } catch (_) {
      if (mounted) _notice('Could not check device biometric support.');
    }
  }

  Future<void> _editProfile() async {
    final user = Supabase.instance.client.auth.currentUser;
    final initial = (user?.userMetadata?['full_name'] as String?) ?? user?.email?.split('@').first ?? '';
    final controller = TextEditingController(text: initial);
    final name = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF111321),
      title: const Text('Edit profile name', style: TextStyle(color: Colors.white)),
      content: TextField(controller: controller, autofocus: true, maxLength: 80,
        style: const TextStyle(color: Colors.white), decoration: const InputDecoration(labelText: 'Full name', labelStyle: TextStyle(color: _profileCyan))),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        TextButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('Save'))],
    ));
    controller.dispose();
    if (name == null || name.isEmpty || !mounted) return;
    setState(() => _savingProfile = true);
    try {
      await Supabase.instance.client.auth.updateUser(UserAttributes(data: {'full_name': name}));
      if (mounted) { setState(() {}); _notice('Profile name updated.'); }
    } catch (error) {
      if (mounted) _notice('Profile update failed: $error');
    } finally {
      if (mounted) setState(() => _savingProfile = false);
    }
  }

  void _choose(String title, String current, List<String> choices, ValueChanged<String> onPick) {
    showModalBottomSheet<void>(
      context: context, backgroundColor: const Color(0xFF111321),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (sheetContext) => SafeArea(child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          for (final choice in choices)
            ListTile(title: Text(choice, style: const TextStyle(color: Colors.white)),
              trailing: choice == current ? const Icon(Icons.check_circle, color: _profileCyan) : null,
              onTap: () { onPick(choice); Navigator.pop(sheetContext); }),
        ]),
      )),
    );
  }

  void _notice(String message) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message), behavior: SnackBarBehavior.floating, backgroundColor: const Color(0xFF29223D)));

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final metadataName = user?.userMetadata?['full_name'];
    final displayName = metadataName is String && metadataName.trim().isNotEmpty
        ? metadataName.trim()
        : (user?.email?.split('@').first ?? 'MJKAI User');
    final displayEmail = user?.email ?? 'No email on account';
    return Scaffold(
    backgroundColor: _profileBg,
    appBar: AppBar(
      backgroundColor: _profileBg, foregroundColor: Colors.white, elevation: 0,
      title: const Text('MY PROFILE', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, letterSpacing: 1.3)),
      actions: [IconButton(tooltip: 'Profile settings', onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen())), icon: const Icon(Icons.more_horiz_rounded))],
    ),
    body: ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 30), children: [
      Container(height: 154, padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(23),
            gradient: const LinearGradient(begin: Alignment.centerLeft, end: Alignment.centerRight,
              colors: [Color(0xFF02070D), Color(0xFF080B18), Color(0xFF10051D)]),
            border: Border.all(color: const Color(0xFF253A62)),
            boxShadow: [BoxShadow(color: _profileCyan.withValues(alpha: .12), blurRadius: 18)]),
          child: Stack(children: [
            Positioned(left: -12, top: 0, bottom: 0, child: Icon(Icons.hub_rounded, size: 142, color: _profileCyan.withValues(alpha: .16))),
            Positioned(right: -12, top: 0, bottom: 0, child: Icon(Icons.memory_rounded, size: 120, color: _profileViolet.withValues(alpha: .12))),
            const Align(alignment: Alignment.center, child: MjkAiLogo(size: 126, borderRadius: 16)),
            Positioned(right: 0, top: 0, child: Icon(Icons.edit_outlined, color: Colors.white.withValues(alpha: .55), size: 16)),
          ]),
        ),
      Transform.translate(offset: const Offset(0, -30), child: Container(
        padding: const EdgeInsets.fromLTRB(15, 8, 15, 16),
        decoration: BoxDecoration(color: const Color(0xFF0D0E18), borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
          border: Border.all(color: const Color(0xFF292B43))),
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          GestureDetector(
            onTap: _changeAvatar,
            child: Stack(children: [
              Container(width: 82, height: 82, decoration: BoxDecoration(shape: BoxShape.circle,
                gradient: const LinearGradient(colors: [_profileCyan, _profileViolet]),
                border: Border.all(color: _profileBg, width: 4)),
                child: CircleAvatar(backgroundColor: const Color(0xFF17213A),
                  backgroundImage: _avatarUrl == null ? null : NetworkImage(_avatarUrl!),
                  child: _avatarUrl == null ? const Icon(Icons.person_rounded, color: Colors.white, size: 42) : null)),
              Positioned(right: 0, bottom: 0, child: Container(padding: const EdgeInsets.all(5), decoration: const BoxDecoration(color: _profileCyan, shape: BoxShape.circle), child: Icon(_savingAvatar ? Icons.hourglass_top : Icons.camera_alt, color: Colors.black, size: 13))),
            ]),
          ),
          const SizedBox(width: 13),
          Expanded(child: Padding(padding: const EdgeInsets.only(bottom: 8), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(displayName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(displayEmail, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFFA5ABC0), fontSize: 11)),
            const SizedBox(height: 7),
            const Row(children: [Icon(Icons.verified_rounded, color: _profileCyan, size: 14), SizedBox(width: 5),
              Text('MJKAI ACCOUNT', style: TextStyle(color: _profileCyan, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: .7))]),
          ]))),
          IconButton(tooltip: 'Edit profile name', onPressed: _savingProfile ? null : _editProfile, icon: _savingProfile ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: _profileCyan)) : const Icon(Icons.edit_outlined, color: _profileCyan)),
        ]),
      )),
      const SizedBox(height: 17),
      _ProfileGroup(title: 'IDENTITY & SECURITY', children: [
        _ProfileRow(icon: Icons.fingerprint_rounded, title: 'Fingerprint & Face Unlock', subtitle: 'Use the biometrics supported by this device', tint: _profileCyan,
          onTap: _checkBiometrics),
        _ProfileRow(icon: Icons.admin_panel_settings_outlined, title: 'Login & Privacy', subtitle: 'Password, sessions and privacy controls', tint: _profileCyan,
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PrivacySecurityScreen()))),
      ]),
      const SizedBox(height: 13),
      _ProfileGroup(title: 'ASSISTANT PREFERENCES', children: [
        _ProfileRow(icon: Icons.language_rounded, title: 'Language', subtitle: 'Change MJKAI language', tint: _profileCyan,
          trailing: _ValueLabel(value: _language),
          onTap: () => _choose('Assistant Language', _language, ['Roman Urdu', 'English'], (v) { setState(() => _language = v); unawaited(_savePreference('assistant_language', v)); })),
        _ProfileRow(icon: Icons.graphic_eq_rounded, title: 'Assistant Voice', subtitle: 'Choose voice and speaking style', tint: _profileViolet,
          trailing: _ValueLabel(value: _voice),
          onTap: () => _choose('Assistant Voice', _voice, ['Nova', 'Alloy', 'Echo', 'Shimmer'], (v) { setState(() => _voice = v); unawaited(_savePreference('assistant_voice', v)); })),
        _ProfileRow(icon: Icons.text_fields_rounded, title: 'Text & Response Style', subtitle: 'Text size and response length', tint: _profileCyan,
          trailing: _ValueLabel(value: _textStyle),
          onTap: () => _choose('Response Style', _textStyle, ['Concise', 'Balanced', 'Detailed'], (v) { setState(() => _textStyle = v); unawaited(_savePreference('response_style', v)); })),
        _ProfileRow(icon: Icons.palette_outlined, title: 'App Theme', subtitle: 'Your selected MJKAI theme cannot be changed here', tint: _profileViolet,
          trailing: const _SmallStatus(label: 'LOCKED', color: _profileCyan),
          onTap: () => _notice('Your selected app theme is locked and will remain unchanged.')),
      ]),
      const SizedBox(height: 13),
      _ProfileGroup(title: 'ACCOUNT MANAGEMENT', children: [
        _ProfileRow(icon: Icons.devices_rounded, title: 'Sync & Connected Devices', subtitle: 'Your MJKAI devices', tint: _profileCyan,
          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SyncDevicesScreen()))),
        _ProfileRow(icon: Icons.download_outlined, title: 'Export Account Data', subtitle: 'Export your account information', tint: _profileViolet,
          onTap: _exportAccountData),
        _ProfileRow(icon: Icons.logout_rounded, title: 'Sign Out', subtitle: 'Sign out from this device', tint: const Color(0xFFFF7185),
          onTap: () async {
            try {
              await Supabase.instance.client.auth.signOut();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                  (route) => false,
                );
              }
            } catch (error) {
              _notice('Sign out failed: $error');
            }
          }),
      ]),
      const SizedBox(height: 20),
      const Text('MJKAI  •  PERSONAL AI ACCOUNT', textAlign: TextAlign.center,
        style: TextStyle(color: Color(0xFF737991), fontSize: 9, letterSpacing: 1.2)),
    ]),
  );
  }
}

class _ProfileGroup extends StatelessWidget {
  const _ProfileGroup({required this.title, required this.children});
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(14, 14, 14, 5),
    decoration: BoxDecoration(color: const Color(0xFF10111B), borderRadius: BorderRadius.circular(19),
      border: Border.all(color: const Color(0xFF292B43))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.only(left: 2, bottom: 8),
        child: Text(title, style: const TextStyle(color: Color(0xFF9FA6C0), fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1.25))),
      ...children,
    ]),
  );
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({required this.icon, required this.title, required this.subtitle, required this.tint, required this.onTap, this.trailing});
  final IconData icon;
  final String title, subtitle;
  final Color tint;
  final Widget? trailing;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Column(children: [
    ListTile(contentPadding: const EdgeInsets.symmetric(horizontal: 1, vertical: 1),
      leading: Container(width: 39, height: 39, decoration: BoxDecoration(color: tint.withValues(alpha: .10), borderRadius: BorderRadius.circular(12)),
        child: Icon(icon, color: tint, size: 21)),
      title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
      subtitle: Padding(padding: const EdgeInsets.only(top: 3), child: Text(subtitle, style: const TextStyle(color: Color(0xFF969DB4), fontSize: 10))),
      trailing: trailing ?? const Icon(Icons.chevron_right_rounded, color: Color(0xFF858BA3), size: 20),
      onTap: onTap),
    const Divider(color: Color(0xFF25283A), height: 1),
  ]);
}

class _SmallStatus extends StatelessWidget {
  const _SmallStatus({required this.label, required this.color});
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
    decoration: BoxDecoration(color: color.withValues(alpha: .10), borderRadius: BorderRadius.circular(20), border: Border.all(color: color.withValues(alpha: .4))),
    child: Text(label, style: TextStyle(color: color, fontSize: 8, fontWeight: FontWeight.bold, letterSpacing: .5)));
}

class _ValueLabel extends StatelessWidget {
  const _ValueLabel({required this.value});
  final String value;
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
    Text(value, style: const TextStyle(color: Color(0xFFB9B8CE), fontSize: 10)),
    const SizedBox(width: 3),
    const Icon(Icons.chevron_right_rounded, color: Color(0xFF858BA3), size: 18),
  ]);
}
