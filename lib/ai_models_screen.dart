import 'package:flutter/material.dart';

const _bg = Color(0xFF050509);
const _panel = Color(0xFF111321);
const _cyan = Color(0xFF00D9FF);
const _blue = Color(0xFF526BFF);
const _violet = Color(0xFF965CFF);

class AiModelsScreen extends StatefulWidget {
  const AiModelsScreen({super.key});
  @override
  State<AiModelsScreen> createState() => _AiModelsScreenState();
}

class _AiModelsScreenState extends State<AiModelsScreen> {
  String _engine = 'Automatic Selection';

  void _notice(String message) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message), backgroundColor: const Color(0xFF29223D), behavior: SnackBarBehavior.floating));

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _bg,
    appBar: AppBar(
      backgroundColor: _bg, foregroundColor: Colors.white, elevation: 0,
      title: const Text('AI MODELS', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
      actions: [IconButton(tooltip: 'Model settings', onPressed: () => _notice('Model preferences will be available after engine integration.'), icon: const Icon(Icons.settings_outlined, color: Colors.white))],
    ),
    body: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 28), children: [
      Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF171B32), Color(0xFF10101D), Color(0xFF171026)]),
        border: Border.all(color: const Color(0xFF303456))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('YOUR AI SYSTEM', style: TextStyle(color: _cyan, fontSize: 10, letterSpacing: 1.6, fontWeight: FontWeight.bold)),
          const SizedBox(height: 9),
          const Text('My Models', style: TextStyle(color: Color(0xFFF4F7FF), fontSize: 28, fontWeight: FontWeight.w800)),
          const SizedBox(height: 5),
          const Text('Manage your personal AI engines', style: TextStyle(color: Color(0xFFA5ABC0), fontSize: 13)),
          const SizedBox(height: 14),
          const Row(children: [
            _Tag(label: 'LOCAL AI', color: Color(0xFF42D99A)),
            SizedBox(width: 8),
            _Tag(label: 'CLOUD AI', color: _blue),
          ]),
        ]),
      ),
      const SizedBox(height: 22),
      const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('Installed Models', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        Text('Model library', style: TextStyle(color: _cyan, fontSize: 11)),
      ]),
      const SizedBox(height: 11),
      _ModelCard(title: 'On-device models', subtitle: 'Models downloaded to this device', icon: Icons.smartphone_rounded,
        action: 'Manage', onTap: () => _notice('Local model manager will connect to the on-device runtime.')),
      const SizedBox(height: 10),
      _ModelCard(title: 'Cloud AI', subtitle: 'Connect and manage cloud model engines', icon: Icons.cloud_outlined,
        action: 'Manage', onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CloudAiScreen()))),
      const SizedBox(height: 10),
      _ModelCard(title: 'Download Models', subtitle: 'Explore compatible models for your device', icon: Icons.download_rounded,
        action: 'Explore', onTap: () => _notice('Model catalogue and downloads will be connected next.')),
      const SizedBox(height: 20),
      Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(
        color: _panel, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFF28283B))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Default AI Engine', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          const Text('Choose which engine MJKAI uses first.', style: TextStyle(color: Color(0xFFA5ABC0), fontSize: 12)),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            value: _engine, dropdownColor: const Color(0xFF19192A),
            decoration: InputDecoration(filled: true, fillColor: const Color(0xFF090A12),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF30304A))),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: _cyan))),
            style: const TextStyle(color: Colors.white, fontSize: 13),
            items: const ['Automatic Selection', 'Local AI First', 'Cloud AI First'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
            onChanged: (v) { if (v != null) setState(() => _engine = v); },
          ),
        ]),
      ),
      const SizedBox(height: 13),
      const Text('Model availability, installation state, device compatibility and download progress will be shown when the model runtime and catalogue are connected.',
        style: TextStyle(color: Color(0xFF88899D), fontSize: 11, height: 1.5)),
    ]),
  );
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.color});
  final String label; final Color color;
  @override
  Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(color: color.withValues(alpha: .10), borderRadius: BorderRadius.circular(30), border: Border.all(color: color.withValues(alpha: .5))),
    child: Text(label, style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: .6)));
}

class _ModelCard extends StatelessWidget {
  const _ModelCard({required this.title, required this.subtitle, required this.icon, required this.action, required this.onTap});
  final String title, subtitle, action; final IconData icon; final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xFF111018), borderRadius: BorderRadius.circular(17),
    child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(17),
      child: Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(borderRadius: BorderRadius.circular(17), border: Border.all(color: const Color(0xFF29283A))),
        child: Row(children: [
          Container(width: 43, height: 43, decoration: BoxDecoration(color: const Color(0xFF171A2C), borderRadius: BorderRadius.circular(13)),
            child: Icon(icon, color: _cyan, size: 22)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(color: Color(0xFFA5ABC0), fontSize: 11)),
          ])),
          Text(action, style: const TextStyle(color: Color(0xFFB8A5FF), fontSize: 11, fontWeight: FontWeight.bold)),
          const SizedBox(width: 3),
          const Icon(Icons.chevron_right, color: Color(0xFF8E8CA3), size: 18),
        ]),
      ),
    ),
  );
}

class CloudAiScreen extends StatefulWidget {
  const CloudAiScreen({super.key});
  @override
  State<CloudAiScreen> createState() => _CloudAiScreenState();
}

class _CloudAiScreenState extends State<CloudAiScreen> {
  String _provider = 'MJKAI Cloud';
  bool _enabled = true;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _bg,
    appBar: AppBar(backgroundColor: _bg, foregroundColor: Colors.white, elevation: 0,
      title: const Text('CLOUD AI', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 1.2))),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22), border: Border.all(color: const Color(0xFF303456)),
        gradient: const LinearGradient(colors: [Color(0xFF171B32), Color(0xFF10101D), Color(0xFF171026)])),
        child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('ONLINE INTELLIGENCE', style: TextStyle(color: _cyan, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.bold)),
          SizedBox(height: 9),
          Text('Cloud AI', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
          SizedBox(height: 5),
          Text('Your online AI engine for powerful tasks and synced access.', style: TextStyle(color: Color(0xFFA5ABC0), fontSize: 13)),
        ]),
      ),
      const SizedBox(height: 18),
      Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFF28283B))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Cloud Connection', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 12),
          SwitchListTile(contentPadding: EdgeInsets.zero, value: _enabled, activeThumbColor: _cyan,
            title: const Text('Enable Cloud AI', style: TextStyle(color: Colors.white, fontSize: 13)),
            subtitle: const Text('Allow MJKAI to use online models', style: TextStyle(color: Color(0xFFA5ABC0), fontSize: 11)),
            onChanged: (v) => setState(() => _enabled = v)),
          const Divider(color: Color(0xFF29283A)),
          const Text('Cloud engine', style: TextStyle(color: Color(0xFFA5ABC0), fontSize: 11)),
          const SizedBox(height: 7),
          DropdownButtonFormField<String>(value: _provider, dropdownColor: const Color(0xFF19192A),
            decoration: const InputDecoration(filled: true, fillColor: Color(0xFF090A12)),
            style: const TextStyle(color: Colors.white, fontSize: 13),
            items: const ['MJKAI Cloud', 'Custom API Provider'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
            onChanged: (v) { if (v != null) setState(() => _provider = v); }),
        ]),
      ),
      const SizedBox(height: 13),
      Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFF28283B))),
        child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Connection details', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
          SizedBox(height: 8),
          Text('Account connection, model selection, API credentials and live connection status will be connected securely during backend integration.', style: TextStyle(color: Color(0xFFA5ABC0), fontSize: 12, height: 1.5)),
        ]),
      ),
    ]),
  );
}
