import 'package:flutter/material.dart';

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
      const Text('Privacy switches on this preview screen are not yet saved to account-wide settings.', style: TextStyle(color: _muted, fontSize: 10)),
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
        _action(Icons.fingerprint, 'Biometric Security', 'Fingerprint or face unlock', () => notice('Biometric authentication integration is pending.')),
        _action(Icons.face_retouching_natural, 'Face Verification', 'Verify your account identity', () => notice('Face verification service is not connected yet.')),
        _action(Icons.key_outlined, 'Password & Login', 'Change password and login options', () => notice('Account login controls will be connected to authentication.')),
        _action(Icons.devices_outlined, 'Active Devices', 'Review signed-in devices', () => notice('Device session management is pending.')),
      ]),
      const SizedBox(height: 20),
      _heading('PRIVACY CONTROLS'),
      _panel([
        _switch(Icons.psychology_outlined, 'Personal Memory', 'Allow MJKAI to remember useful details', memory, (v) => setState(() => memory = v)),
        _switch(Icons.analytics_outlined, 'Usage Analytics', 'Share anonymous usage statistics', analytics, (v) => setState(() => analytics = v)),
        _switch(Icons.share_outlined, 'Optional Data Sharing', 'Allow optional data sharing', dataSharing, (v) => setState(() => dataSharing = v)),
      ]),
      const SizedBox(height: 20),
      _heading('DATA MANAGEMENT'),
      _panel([
        _action(Icons.download_outlined, 'Export My Data', 'Request a copy of your account data', () => notice('Data export will be available after account storage is connected.')),
        _action(Icons.delete_outline, 'Delete Account & Data', 'Permanently remove your account', () => _confirmDelete()),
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

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      backgroundColor: const Color(0xFF171522),
      title: const Text('Delete account?', style: TextStyle(color: Colors.white)),
      content: const Text('Account deletion is not connected yet. This action will not delete anything in this preview.',
        style: TextStyle(color: _muted)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
        TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Continue', style: TextStyle(color: Colors.redAccent))),
      ]));
    if (confirmed == true && mounted) notice('Account deletion service is not connected yet.');
  }
}
