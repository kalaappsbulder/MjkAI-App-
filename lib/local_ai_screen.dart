import 'package:flutter/material.dart';

const _bg = Color(0xFF080B12);
const _panel = Color(0xFF111827);
const _cyan = Color(0xFF00D9FF);
const _violet = Color(0xFF965CFF);
const _muted = Color(0xFF9298AA);

class LocalAiScreen extends StatefulWidget {
  const LocalAiScreen({super.key});
  @override
  State<LocalAiScreen> createState() => _LocalAiScreenState();
}

class _LocalAiScreenState extends State<LocalAiScreen> {
  bool offlineMode = false;
  bool localFirst = false;
  bool autoUpdates = false;

  void notice(String message) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message), behavior: SnackBarBehavior.floating,
      backgroundColor: const Color(0xFF29223D)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg, elevation: 0,
        title: const Text('Local AI', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          const Text('On-device intelligence for MJKAI', style: TextStyle(color: _muted, fontSize: 13)),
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
                  child: const Icon(Icons.smartphone_rounded, color: _cyan, size: 25)),
                const SizedBox(width: 12),
                const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('This Device', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  SizedBox(height: 3),
                  Text('Local model environment', style: TextStyle(color: _muted, fontSize: 11)),
                ])),
                Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: const Color(0xFF302B1B), borderRadius: BorderRadius.circular(20)),
                  child: const Text('SETUP', style: TextStyle(color: Color(0xFFE8C36A), fontSize: 10, fontWeight: FontWeight.bold))),
              ]),
              const SizedBox(height: 16),
              const Text('Runtime not connected', style: TextStyle(color: _cyan, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              const Text('Connect a supported local inference runtime and install a compatible model to use MJKAI offline.',
                style: TextStyle(color: Color(0xFFC6D1E2), fontSize: 12, height: 1.45)),
              const Divider(color: Color(0xFF34405B), height: 24),
              _summaryRow('Installed models', 'Not detected'),
              const SizedBox(height: 9),
              _summaryRow('Runtime', 'Not connected'),
              const SizedBox(height: 9),
              _summaryRow('Offline availability', 'After setup'),
            ]),
          ),
          const SizedBox(height: 20),
          const Text('INSTALLED MODELS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: .8)),
          const SizedBox(height: 10),
          Container(padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFF292C40))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(width: 40, height: 40, decoration: BoxDecoration(color: _violet.withValues(alpha: .13), borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.memory_rounded, color: _violet)),
                const SizedBox(width: 11),
                const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('No model detected', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
                  SizedBox(height: 3),
                  Text('Your downloaded models will appear here', style: TextStyle(color: _muted, fontSize: 10)),
                ])),
                const Icon(Icons.chevron_right, color: _muted),
              ]),
              const SizedBox(height: 13),
              const Text('Qwen 3 4B can be added when its model files are available and device compatibility is checked.',
                style: TextStyle(color: _muted, fontSize: 11, height: 1.45)),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => notice('Model details will be available after the model catalog is connected.'),
                icon: const Icon(Icons.info_outline, color: _cyan, size: 18),
                label: const Text('Model details', style: TextStyle(color: Colors.white)),
                style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFF465078))),
              ),
            ]),
          ),
          const SizedBox(height: 20),
          const Text('LOCAL AI CONTROLS', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: .8)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
            decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFF292C40))),
            child: Column(children: [
              _switchRow('Offline mode', 'Use installed models without internet', offlineMode,
                (v) => setState(() => offlineMode = v)),
              const Divider(color: Color(0xFF292C40), height: 1),
              _switchRow('Local AI first', 'Prefer on-device inference', localFirst,
                (v) => setState(() => localFirst = v)),
              const Divider(color: Color(0xFF292C40), height: 1),
              _switchRow('Auto-download updates', 'Manage model updates automatically', autoUpdates,
                (v) => setState(() => autoUpdates = v)),
            ]),
          ),
          const SizedBox(height: 17),
          OutlinedButton.icon(
            onPressed: () => notice('Model catalog and secure model download manager are not connected yet.'),
            icon: const Icon(Icons.download_rounded, color: _cyan),
            label: const Text('Download Local Model', style: TextStyle(color: Colors.white)),
            style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFF465078)),
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
          ),
          const SizedBox(height: 10),
          const Text('Runtime detection, model downloads, device compatibility checks and offline inference require integration. Settings on this screen are currently local UI state.',
            textAlign: TextAlign.center, style: TextStyle(color: _muted, fontSize: 10, height: 1.45)),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value) => Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
    Text(label, style: const TextStyle(color: _muted, fontSize: 12)),
    Text(value, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
  ]);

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
