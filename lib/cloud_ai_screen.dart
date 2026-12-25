import 'package:flutter/material.dart';

const _bg = Color(0xFF080B12);
const _panel = Color(0xFF111827);
const _cyan = Color(0xFF00D9FF);
const _muted = Color(0xFF9298AA);

class CloudAiScreen extends StatelessWidget {
  const CloudAiScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _bg,
    appBar: AppBar(
      backgroundColor: _bg,
      elevation: 0,
      iconTheme: const IconThemeData(color: Colors.white),
      title: const Text('MJ KAI RUNTIME', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(21),
            gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [Color(0xFF14243A), Color(0xFF111827), Color(0xFF171329)]),
            border: Border.all(color: const Color(0xFF34405B)),
          ),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.memory_rounded, color: _cyan, size: 30),
            SizedBox(height: 14),
            Text('MjkAI-1', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            SizedBox(height: 5),
            Text('Dedicated inference runtime', style: TextStyle(color: _muted, fontSize: 12)),
            SizedBox(height: 18),
            Text('Connection pending', style: TextStyle(color: Color(0xFFFFC56D), fontSize: 17, fontWeight: FontWeight.bold)),
            SizedBox(height: 6),
            Text('The backend adapter is prepared. The runtime service must be deployed, its private endpoint configured, and a real test response verified before online chat is enabled.', style: TextStyle(color: Color(0xFFC6D1E2), fontSize: 12, height: 1.5)),
          ]),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFF292C40))),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('CONNECTION CHECKLIST', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: .8)),
            SizedBox(height: 12),
            _StatusLine(label: 'Model artifact in MjkAI-Core', complete: true),
            _StatusLine(label: 'Inference runtime deployment', complete: false),
            _StatusLine(label: 'Private backend endpoint', complete: false),
            _StatusLine(label: 'Authenticated chat test', complete: false),
          ]),
        ),
      ],
    ),
  );
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({required this.label, required this.complete});
  final String label;
  final bool complete;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(children: [
      Icon(complete ? Icons.check_circle : Icons.radio_button_unchecked,
        color: complete ? const Color(0xFF43D69B) : _muted, size: 18),
      const SizedBox(width: 10),
      Expanded(child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 12))),
      Text(complete ? 'DONE' : 'PENDING', style: TextStyle(color: complete ? const Color(0xFF43D69B) : _muted, fontSize: 9, fontWeight: FontWeight.bold)),
    ]),
  );
}
