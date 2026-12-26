import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'welcome_screen.dart';

const _bg = Color(0xFF030306);
const _cyan = Color(0xFF38D9FF);
const _muted = Color(0xFF9B96A8);

class SyncDevicesScreen extends StatefulWidget {
  const SyncDevicesScreen({super.key});
  @override
  State<SyncDevicesScreen> createState() => _SyncDevicesScreenState();
}

class _SyncDevicesScreenState extends State<SyncDevicesScreen> {
  bool _busy = false;

  void _notice(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: const Color(0xFF29223D),
      behavior: SnackBarBehavior.floating,
    ));
  }

  Future<void> _signOutOtherDevices() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await Supabase.instance.client.auth.signOut(scope: SignOutScope.others);
      _notice('Other active sessions have been signed out.');
    } catch (error) {
      _notice('Could not revoke other sessions: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signOutThisDevice() async {
    if (_busy) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF171522),
        title: const Text('Sign out this device?', style: TextStyle(color: Colors.white)),
        content: const Text('You will need to sign in again to use MjkAI on this device.', style: TextStyle(color: _muted)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sign out', style: TextStyle(color: Colors.redAccent))),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await Supabase.instance.client.auth.signOut(scope: SignOutScope.local);
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const WelcomeScreen()),
        (route) => false,
      );
    } catch (error) {
      _notice('Sign out failed: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),
        title: const Text('Sync & Devices', style: TextStyle(color: Colors.white)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const Text('Account Sessions',
              style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            const Text('Manage the sessions connected to your MjkAI account.',
              style: TextStyle(color: _muted, fontSize: 13)),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF101018),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFF33294A)),
              ),
              child: Row(children: [
                const Icon(Icons.smartphone, color: _cyan, size: 30),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Current signed-in account', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(user?.email ?? 'Active account session',
                    style: const TextStyle(color: _muted, fontSize: 11)),
                ])),
                const Text('ACTIVE', style: TextStyle(color: Color(0xFF00D9A6), fontSize: 9, fontWeight: FontWeight.bold)),
              ]),
            ),
            const SizedBox(height: 14),
            const Text('For privacy, this screen does not invent device details. Supabase manages session revocation; individual remote device names and live location are not available from the current app backend.',
              style: TextStyle(color: _muted, fontSize: 11, height: 1.5)),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _busy ? null : _signOutOtherDevices,
                icon: const Icon(Icons.devices_outlined),
                label: const Text('Sign out other devices'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _cyan,
                  side: const BorderSide(color: Color(0xFF3A5270)),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _busy ? null : _signOutThisDevice,
                icon: const Icon(Icons.logout),
                label: const Text('Sign out this device'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF5B2430),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
            if (_busy) const Padding(
              padding: EdgeInsets.only(top: 18),
              child: Center(child: CircularProgressIndicator(color: _cyan)),
            ),
          ],
        ),
      ),
    );
  }
}
