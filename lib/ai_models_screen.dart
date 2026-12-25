import 'package:flutter/material.dart';
import 'services/backend_api.dart';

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
      _EngineSection(
        icon: Icons.smartphone_rounded, title: 'Local AI',
        subtitle: 'Run AI models directly on your device', tint: const Color(0xFF42D99A),
        initiallyExpanded: true,
        child: Column(children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.memory_rounded, color: _cyan, size: 30),
            title: const Text('MjkAI-1 Local Engine', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            subtitle: const Text('Model files and runtime are not connected yet', style: TextStyle(color: Color(0xFFA5ABC0), fontSize: 11)),
            trailing: TextButton(onPressed: () => _notice('The MjkAI-1 model will be available after runtime integration.'), child: const Text('Download')),
          ),
          const Divider(color: Color(0xFF29283A)),
          Align(alignment: Alignment.centerLeft, child: TextButton.icon(
            onPressed: () => _notice('The MjkAI-1 model catalogue is not connected yet.'),
            icon: const Icon(Icons.download_rounded, size: 18), label: const Text('Local model setup pending'))),
        ]),
      ),
      const SizedBox(height: 10),
      _EngineSection(
        icon: Icons.cloud_outlined, title: 'Cloud AI',
        subtitle: 'Access online AI models', tint: _violet,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SwitchListTile(contentPadding: EdgeInsets.zero, value: true, activeThumbColor: _cyan,
            title: const Text('Enable Cloud AI', style: TextStyle(color: Colors.white, fontSize: 13)),
            subtitle: const Text('Allow MJKAI to use online models', style: TextStyle(color: Color(0xFFA5ABC0), fontSize: 11)),
            onChanged: (_) => _notice('Cloud connection settings will be saved after backend integration.')),
          const Divider(color: Color(0xFF29283A)),
          const Text('Cloud engine', style: TextStyle(color: Color(0xFFA5ABC0), fontSize: 11)),
          const SizedBox(height: 6),
          Container(width: double.infinity, padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFF090A12), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF30304A))),
            child: const Row(children: [
              Icon(Icons.cloud_outlined, color: _violet, size: 20), SizedBox(width: 9),
              Expanded(child: Text('MJKAI Cloud', style: TextStyle(color: Colors.white, fontSize: 13))),
              Text('Not connected', style: TextStyle(color: Color(0xFFA5ABC0), fontSize: 11)),
            ])),
          Align(alignment: Alignment.centerRight, child: TextButton.icon(
            onPressed: () => _notice('Secure cloud account connection will be integrated with the backend.'),
            icon: const Icon(Icons.link_rounded, size: 17), label: const Text('Connect'))),
        ]),
      ),
      const SizedBox(height: 18),
      const Text('Live Cloud Availability', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
      const SizedBox(height: 9),
      FutureBuilder<List<Map<String, dynamic>>>(
        future: MjkAiBackend.instance.getProviders(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Padding(padding: EdgeInsets.all(12), child: Center(child: CircularProgressIndicator(color: _cyan)));
          }
          if (snapshot.hasError) {
            return Text('Cloud status unavailable: ${snapshot.error}', style: const TextStyle(color: Color(0xFFA5ABC0), fontSize: 11));
          }
          final providers = (snapshot.data ?? const <Map<String, dynamic>>[]).take(16).toList();
          if (providers.isEmpty) return const Text('No cloud models are configured.', style: TextStyle(color: Color(0xFFA5ABC0), fontSize: 11));
          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFF28283B))),
            child: Column(children: [
              for (int i = 0; i < providers.length; i++) ...[
                Row(children: [
                  Icon(Icons.circle, size: 8, color: providers[i]['is_available'] == true ? const Color(0xFF42D99A) : const Color(0xFFFFB45E)),
                  const SizedBox(width: 9),
                  Expanded(child: Text((providers[i]['role'] as String? ?? 'cloud').replaceAll('_', ' ').toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700))),
                  Text(providers[i]['is_available'] == true ? 'Ready' : 'Standby',
                    style: TextStyle(color: providers[i]['is_available'] == true ? const Color(0xFF42D99A) : const Color(0xFFFFB45E), fontSize: 10)),
                ]),
                if (i != providers.length - 1) const Divider(color: Color(0xFF29283A), height: 14),
              ],
            ]),
          );
        },
      ),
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

class _EngineSection extends StatelessWidget {
  const _EngineSection({required this.icon, required this.title, required this.subtitle,
    required this.tint, required this.child, this.initiallyExpanded = false});
  final IconData icon;
  final String title, subtitle;
  final Color tint;
  final Widget child;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(color: const Color(0xFF0D0E18), borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFF292D49))),
    child: Theme(data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        initiallyExpanded: initiallyExpanded,
        iconColor: const Color(0xFFA5ABC0), collapsedIconColor: const Color(0xFFA5ABC0),
        tilePadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
        childrenPadding: const EdgeInsets.fromLTRB(15, 0, 15, 12),
        leading: Icon(icon, color: tint, size: 25),
        title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(color: Color(0xFFA5ABC0), fontSize: 11)),
        children: [child],
      )),
  );
}
