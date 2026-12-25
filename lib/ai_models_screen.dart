import 'package:flutter/material.dart';

const _bg = Color(0xFF050509);
const _panel = Color(0xFF111321);
const _cyan = Color(0xFF00D9FF);
const _muted = Color(0xFFA5ABC0);

class AiModelsScreen extends StatelessWidget {
  const AiModelsScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _bg,
    appBar: AppBar(
      backgroundColor: _bg,
      foregroundColor: Colors.white,
      elevation: 0,
      title: const Text('MJ KAI ENGINE', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, letterSpacing: 1.1)),
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(19),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [Color(0xFF171B32), Color(0xFF10101D), Color(0xFF171026)]),
            border: Border.all(color: const Color(0xFF303456)),
          ),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('YOUR AI SYSTEM', style: TextStyle(color: _cyan, fontSize: 10, letterSpacing: 1.6, fontWeight: FontWeight.bold)),
            SizedBox(height: 9),
            Text('MjkAI-1', style: TextStyle(color: Colors.white, fontSize: 29, fontWeight: FontWeight.w800)),
            SizedBox(height: 5),
            Text('One dedicated model identity for MjkAI.', style: TextStyle(color: _muted, fontSize: 12)),
          ]),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFF292D49))),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(Icons.memory_rounded, color: _cyan, size: 25),
              SizedBox(width: 10),
              Expanded(child: Text('MjkAI-1 Inference Engine', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold))),
              Text('ONLINE', style: TextStyle(color: Color(0xFF43D69B), fontSize: 10, fontWeight: FontWeight.bold)),
            ]),
            SizedBox(height: 14),
            Text('Runtime connected', style: TextStyle(color: Color(0xFF43D69B), fontSize: 17, fontWeight: FontWeight.bold)),
            SizedBox(height: 6),
            Text('The MjkAI-Core inference service is live, and the backend has received a real model response. Final signed-in Flutter chat testing is still pending.', style: TextStyle(color: _muted, fontSize: 12, height: 1.5)),
          ]),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFF292D49))),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('ENGINE POLICY', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('• MjkAI-1 is the only configured model identity.\n• No external model catalogue or provider fallback is enabled.\n• Cloud inference is connected. Signed-in app chat still needs an end-to-end account test.', style: TextStyle(color: _muted, fontSize: 12, height: 1.7)),
          ]),
        ),
      ],
    ),
  );
}
