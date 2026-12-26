import 'package:flutter/material.dart';
import 'ai_models_screen.dart';

const _bg = Color(0xFF080B12);
const _cyan = Color(0xFF00D9FF);
const _muted = Color(0xFF9298AA);

class LocalAiScreen extends StatelessWidget {
  const LocalAiScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _bg,
    appBar: AppBar(
      backgroundColor: _bg,
      elevation: 0,
      title: const Text('Local AI', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      iconTheme: const IconThemeData(color: Colors.white),
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        const Text('On-device intelligence for MJKAI', style: TextStyle(color: _muted, fontSize: 13)),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(21),
            gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [Color(0xFF14243A), Color(0xFF111827), Color(0xFF171329)]),
            border: Border.all(color: const Color(0xFF34405B)),
          ),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(Icons.smartphone_rounded, color: _cyan, size: 28),
              SizedBox(width: 11),
              Expanded(child: Text('This Device', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold))),
              Text('NOT SET UP', style: TextStyle(color: Color(0xFFE8C36A), fontSize: 10, fontWeight: FontWeight.bold)),
            ]),
            SizedBox(height: 17),
            Text('Local runtime not connected', style: TextStyle(color: _cyan, fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 6),
            Text('This app currently uses the connected MJKAI cloud inference service. On-device model files, runtime detection and offline inference are not configured, so offline controls are not shown as if they were working.',
              style: TextStyle(color: Color(0xFFC6D1E2), fontSize: 12, height: 1.5)),
            Divider(color: Color(0xFF34405B), height: 25),
            _StatusLine(label: 'Installed local models', value: 'Not detected'),
            SizedBox(height: 10),
            _StatusLine(label: 'On-device runtime', value: 'Not connected'),
            SizedBox(height: 10),
            _StatusLine(label: 'Offline availability', value: 'Unavailable'),
          ]),
        ),
        const SizedBox(height: 18),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AiModelsScreen())),
            icon: const Icon(Icons.memory_rounded, color: _cyan),
            label: const Text('View current AI engine', style: TextStyle(color: Colors.white)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFF465078)),
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
          ),
        ),
      ],
    ),
  );
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label, style: const TextStyle(color: _muted, fontSize: 12)),
      Text(value, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
    ],
  );
}
