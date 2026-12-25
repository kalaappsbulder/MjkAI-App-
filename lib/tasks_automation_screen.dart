import 'package:flutter/material.dart';

const _bg = Color(0xFF080B12);
const _panel = Color(0xFF111827);
const _cyan = Color(0xFF00D9FF);
const _violet = Color(0xFF965CFF);
const _muted = Color(0xFF9298AA);

class TasksAutomationScreen extends StatelessWidget {
  const TasksAutomationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        title: const Text('Tasks & Automation',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          const Text('Your AI work, in one place',
              style: TextStyle(color: _muted, fontSize: 13)),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: _panel,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFF34405B)),
              boxShadow: [BoxShadow(color: _violet.withValues(alpha: .10), blurRadius: 24)],
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(width: 42, height: 42,
                  decoration: BoxDecoration(color: const Color(0xFF182B40), borderRadius: BorderRadius.circular(13)),
                  child: const Icon(Icons.psychology_alt_outlined, color: _cyan)),
                const SizedBox(width: 11),
                const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('MJKAI Research Project', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  SizedBox(height: 3),
                  Text('Project ID: MJK-001', style: TextStyle(color: _muted, fontSize: 11)),
                ])),
                Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: const Color(0xFF10362E), borderRadius: BorderRadius.circular(20)),
                  child: const Text('ACTIVE', style: TextStyle(color: Color(0xFF43D69B), fontSize: 10, fontWeight: FontWeight.bold))),
              ]),
              const SizedBox(height: 18),
              const Text('AI is researching, processing information and completing project tasks automatically.',
                  style: TextStyle(color: Color(0xFFDCE5F5), height: 1.45, fontSize: 13)),
              const SizedBox(height: 18),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Overall progress', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                const Text('65%', style: TextStyle(color: _cyan, fontSize: 19, fontWeight: FontWeight.bold)),
              ]),
              const SizedBox(height: 9),
              ClipRRect(borderRadius: BorderRadius.circular(10),
                child: const LinearProgressIndicator(value: .65, minHeight: 8,
                  backgroundColor: Color(0xFF263248), valueColor: AlwaysStoppedAnimation(_cyan))),
              const SizedBox(height: 17),
              Container(width: double.infinity, padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(color: const Color(0xFF0B1220), borderRadius: BorderRadius.circular(15)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('CURRENT STEP', style: TextStyle(color: _muted, fontSize: 10, letterSpacing: .8)),
                  const SizedBox(height: 7),
                  const Text('Analysing project data', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  const Row(children: [
                    SizedBox(width: 15, height: 15, child: CircularProgressIndicator(strokeWidth: 2, color: _cyan)),
                    SizedBox(width: 8),
                    Text('AI working automatically', style: TextStyle(color: _cyan, fontSize: 11)),
                  ]),
                  const Divider(color: Color(0xFF263248), height: 22),
                  _metric('Completed steps', '4'),
                  const SizedBox(height: 8),
                  _metric('Remaining steps', '2'),
                ]),
              ),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(child: _statusButton(Icons.play_circle_outline, 'Active', const Color(0xFF43D69B), const Color(0xFF102C28))),
                const SizedBox(width: 7),
                Expanded(child: _statusButton(Icons.autorenew, 'Auto Continue', _cyan, const Color(0xFF17253B))),
                const SizedBox(width: 7),
                Expanded(child: _statusButton(Icons.cancel_outlined, 'Reject', const Color(0xFFFF7188), const Color(0xFF351C27))),
              ]),
              const SizedBox(height: 11),
              const Text('Continue / Retry appears here only if the AI fails, pauses unexpectedly, or needs your input. Otherwise it resumes automatically.',
                  style: TextStyle(color: _muted, fontSize: 10, height: 1.45)),
            ]),
          ),
          const SizedBox(height: 18),
          Container(padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF292C40))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Project activity', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
              const SizedBox(height: 13),
              _activity(Icons.check_circle, const Color(0xFF43D69B), 'Data collection completed', 'Steps 1–3', 'DONE'),
              const Divider(color: Color(0xFF292C40), height: 20),
              _activity(Icons.sync, _cyan, 'Analysing project data', 'Current step', 'RUNNING'),
              const Divider(color: Color(0xFF292C40), height: 20),
              _activity(Icons.schedule, _muted, 'Prepare final report', 'Next step', 'WAITING'),
            ]),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Project creation will be connected to the task engine.'))),
            icon: const Icon(Icons.add, color: _cyan),
            label: const Text('Create New Project', style: TextStyle(color: Colors.white)),
            style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFF465078)),
              padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
          ),
        ],
      ),
    );
  }

  static Widget _metric(String label, String value) => Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
    Text(label, style: const TextStyle(color: _muted, fontSize: 12)),
    Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
  ]);

  static Widget _statusButton(IconData icon, String label, Color color, Color fill) => Container(
    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
    decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(12)),
    child: Column(children: [
      Icon(icon, color: color, size: 20),
      const SizedBox(height: 5),
      Text(label, textAlign: TextAlign.center, style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.w600)),
    ]),
  );

  static Widget _activity(IconData icon, Color color, String title, String subtitle, String status) => Row(children: [
    Icon(icon, color: color, size: 19),
    const SizedBox(width: 10),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
      const SizedBox(height: 3),
      Text(subtitle, style: const TextStyle(color: _muted, fontSize: 10)),
    ])),
    Text(status, style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.bold)),
  ]);
}
