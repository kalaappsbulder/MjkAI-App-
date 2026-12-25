import 'package:flutter/material.dart';

const _bg = Color(0xFF080B12);
const _panel = Color(0xFF111827);
const _cyan = Color(0xFF00D9FF);
const _violet = Color(0xFF965CFF);
const _muted = Color(0xFF9298AA);

class CloudAiScreen extends StatefulWidget {
  const CloudAiScreen({super.key});
  @override
  State<CloudAiScreen> createState() => _CloudAiScreenState();
}

class _CloudAiScreenState extends State<CloudAiScreen> {
  bool failover = true;
  bool cloudFirst = true;
  bool askPaid = true;
  String provider = 'Automatic Selection';

  void notice(String message) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message), behavior: SnackBarBehavior.floating,
      backgroundColor: const Color(0xFF29223D)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg, elevation: 0,
        title: const Text('Cloud AI', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          const Text('Online intelligence for MJKAI', style: TextStyle(color: _muted, fontSize: 13)),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(21),
              gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: [Color(0xFF14243A), Color(0xFF111827), Color(0xFF171329)]),
              border: Border.all(color: const Color(0xFF34405B)),
              boxShadow: [BoxShadow(color: _cyan.withValues(alpha: .08), blurRadius: 24)],
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(width: 44, height: 44,
                  decoration: BoxDecoration(color: const Color(0xFF102D40), borderRadius: BorderRadius.circular(14)),
                  child: const Icon(Icons.cloud_outlined, color: _cyan, size: 25)),
                const SizedBox(width: 12),
                const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Cloud connection', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  SizedBox(height: 3),
                  Text('Online AI service overview', style: TextStyle(color: _muted, fontSize: 11)),
                ])),
                Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: const Color(0xFF10362E), borderRadius: BorderRadius.circular(20)),
                  child: const Text('SETUP', style: TextStyle(color: Color(0xFF43D69B), fontSize: 10, fontWeight: FontWeight.bold))),
              ]),
              const SizedBox(height: 16),
              const Text('Provider setup required', style: TextStyle(color: _cyan, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              const Text('Connect a cloud provider to enable online model requests. Live connectivity is not configured yet.',
                style: TextStyle(color: Color(0xFFC6D1E2), fontSize: 12, height: 1.45)),
              const Divider(color: Color(0xFF34405B), height: 24),
              _summaryRow('Default provider', provider),
              const SizedBox(height: 9),
              _summaryRow('Connection mode', 'Automatic'),
            ]),
          ),
          const SizedBox(height: 20),
          const Text('AI PROVIDERS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: .8)),
          const SizedBox(height: 10),
          _providerCard(Icons.auto_awesome, _cyan, 'Primary AI Provider',
            'Your preferred cloud model', 'DEFAULT', () => notice('Choose and connect a provider in a future integration step.')),
          const SizedBox(height: 9),
          _providerCard(Icons.account_tree_outlined, _violet, 'Backup AI Provider',
            'Fallback when primary is unavailable', 'BACKUP', () => notice('Backup provider setup is not connected yet.')),
          const SizedBox(height: 9),
          _providerCard(Icons.tune_rounded, const Color(0xFF43D69B), 'Custom Provider',
            'Add your own API endpoint', 'CUSTOM', () => notice('Custom API endpoint setup will be added with secure credential storage.')),
          const SizedBox(height: 20),
          const Text('CLOUD AI PREFERENCES', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: .8)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
            decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFF292C40))),
            child: Column(children: [
              _switchRow('Automatic failover', 'Use backup if primary fails', failover,
                (v) => setState(() => failover = v)),
              const Divider(color: Color(0xFF292C40), height: 1),
              _switchRow('Cloud-first mode', 'Prefer online AI when available', cloudFirst,
                (v) => setState(() => cloudFirst = v)),
              const Divider(color: Color(0xFF292C40), height: 1),
              _switchRow('Ask before paid usage', 'Approval for chargeable requests', askPaid,
                (v) => setState(() => askPaid = v)),
            ]),
          ),
          const SizedBox(height: 17),
          OutlinedButton.icon(
            onPressed: () => notice('Provider connection flow is not implemented yet.'),
            icon: const Icon(Icons.add, color: _cyan),
            label: const Text('Add Cloud Provider', style: TextStyle(color: Colors.white)),
            style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFF465078)),
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
          ),
          const SizedBox(height: 10),
          const Text('Provider connections, API credentials, model selection and failover require secure backend integration. Preferences on this screen are currently local UI state.',
            textAlign: TextAlign.center, style: TextStyle(color: _muted, fontSize: 10, height: 1.45)),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value) => Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
    Text(label, style: const TextStyle(color: _muted, fontSize: 12)),
    Text(value, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
  ]);

  Widget _providerCard(IconData icon, Color accent, String title, String subtitle, String tag, VoidCallback onTap) =>
    InkWell(onTap: onTap, borderRadius: BorderRadius.circular(17),
      child: Container(padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(17),
          border: Border.all(color: const Color(0xFF292C40))),
        child: Row(children: [
          Container(width: 40, height: 40, decoration: BoxDecoration(color: accent.withValues(alpha: .12), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: accent)),
          const SizedBox(width: 11),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 3),
            Text(subtitle, style: const TextStyle(color: _muted, fontSize: 10)),
          ])),
          Text(tag, style: TextStyle(color: accent, fontSize: 9, fontWeight: FontWeight.bold)),
          const SizedBox(width: 5),
          const Icon(Icons.chevron_right, color: _muted, size: 19),
        ])));

  Widget _switchRow(String title, String subtitle, bool value, ValueChanged<bool> onChanged) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 9),
    child: Row(children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12)),
        const SizedBox(height: 3),
        Text(subtitle, style: const TextStyle(color: _muted, fontSize: 10)),
      ])),
      Switch(value: value, onChanged: onChanged, activeColor: _cyan, activeTrackColor: _cyan.withValues(alpha: .3)),
    ]),
  );
}
