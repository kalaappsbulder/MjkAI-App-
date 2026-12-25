import 'package:flutter/material.dart';
import 'services/backend_api.dart';

const _bg = Color(0xFF080B12);
const _panel = Color(0xFF111827);
const _cyan = Color(0xFF00D9FF);
const _violet = Color(0xFF965CFF);
const _muted = Color(0xFF9298AA);

class TasksAutomationScreen extends StatefulWidget {
  const TasksAutomationScreen({super.key});
  @override
  State<TasksAutomationScreen> createState() => _TasksAutomationScreenState();
}

class _TasksAutomationScreenState extends State<TasksAutomationScreen> {
  List<Map<String, dynamic>> jobs = [];
  bool loading = true;
  bool submitting = false;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final rows = await MjkAiBackend.instance.getJobs();
      if (mounted) setState(() { jobs = rows; loading = false; });
    } catch (e) {
      if (mounted) setState(() => loading = false);
      if (mounted) _notice('Could not load tasks: $e');
    }
  }

  void _notice(String message) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message), backgroundColor: const Color(0xFF29223D), behavior: SnackBarBehavior.floating));

  Future<void> _newTask() async {
    final prompt = TextEditingController();
    await showModalBottomSheet<void>(context: context, isScrollControlled: true, backgroundColor: _panel,
      builder: (sheet) => Padding(padding: EdgeInsets.fromLTRB(18, 20, 18, MediaQuery.of(sheet).viewInsets.bottom + 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Give MJKAI a task', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          TextField(controller: prompt, maxLines: 4, style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(hintText: 'Describe what you want MJKAI to do...', hintStyle: const TextStyle(color: _muted),
              filled: true, fillColor: const Color(0xFF0A101B), border: OutlineInputBorder(borderRadius: BorderRadius.circular(13)))),
          const SizedBox(height: 14),
          SizedBox(width: double.infinity, child: FilledButton(
            onPressed: submitting ? null : () async {
              final value = prompt.text.trim();
              if (value.isEmpty) return;
              setState(() => submitting = true);
              try {
                await MjkAiBackend.instance.createJob(value);
                if (sheet.mounted) Navigator.pop(sheet);
                await _load();
                if (mounted) _notice('Task added to MJKAI worker queue.');
              } catch (e) {
                if (mounted) _notice('Task could not be submitted: $e');
              } finally { if (mounted) setState(() => submitting = false); }
            }, child: Text(submitting ? 'Sending...' : 'Start task'))),
        ])));
    prompt.dispose();
  }

  Color _statusColor(String status) => switch (status) {
    'completed' => const Color(0xFF43D69B),
    'failed' => const Color(0xFFFF7188),
    'queued' => const Color(0xFFFFC66D),
    _ => _cyan,
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _bg,
    appBar: AppBar(backgroundColor: _bg, elevation: 0, title: const Text('Tasks & Automation',
      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      iconTheme: const IconThemeData(color: Colors.white),
      actions: [IconButton(onPressed: _load, icon: const Icon(Icons.refresh, color: _cyan))]),
    floatingActionButton: FloatingActionButton.extended(onPressed: _newTask, backgroundColor: _violet,
      icon: const Icon(Icons.add, color: Colors.white), label: const Text('New task', style: TextStyle(color: Colors.white))),
    body: loading ? const Center(child: CircularProgressIndicator(color: _cyan)) : RefreshIndicator(
      onRefresh: _load, color: _cyan,
      child: jobs.isEmpty ? ListView(children: const [
        SizedBox(height: 110), Icon(Icons.task_alt_rounded, color: _violet, size: 48),
        SizedBox(height: 14), Center(child: Text('No tasks yet', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18))),
        SizedBox(height: 7), Center(child: Text('Create a task and MJKAI will add it to the worker queue.', style: TextStyle(color: _muted, fontSize: 12))),
      ]) : ListView(padding: const EdgeInsets.fromLTRB(16, 10, 16, 100), children: [
        const Text('Your AI work, in one place', style: TextStyle(color: _muted, fontSize: 13)),
        const SizedBox(height: 14),
        for (final job in jobs) _jobCard(job),
      ]),
    ),
  );

  Widget _jobCard(Map<String, dynamic> job) {
    final status = (job['status'] as String? ?? 'queued').toLowerCase();
    final color = _statusColor(status);
    final prompt = job['prompt'] as String? ?? 'MJKAI task';
    final result = job['result'] as String? ?? job['error'] as String? ?? '';
    return Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF293750))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Icon(Icons.psychology_alt_outlined, color: _cyan, size: 22),
          const SizedBox(width: 9),
          Expanded(child: Text(prompt, maxLines: 2, overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13))),
          Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(color: color.withValues(alpha: .12), borderRadius: BorderRadius.circular(20)),
            child: Text(status.toUpperCase(), style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.bold))),
        ]),
        const SizedBox(height: 10),
        Text('Created: ${job['created_at'] ?? ''}', style: const TextStyle(color: _muted, fontSize: 10)),
        if (status == 'planning' || status == 'coding' || status == 'reviewing') ...[
          const SizedBox(height: 10),
          const LinearProgressIndicator(minHeight: 4, backgroundColor: Color(0xFF263248), valueColor: AlwaysStoppedAnimation(_cyan)),
        ],
        if (result.isNotEmpty) ...[
          const SizedBox(height: 10),
          OutlinedButton(onPressed: () => showModalBottomSheet<void>(context: context, isScrollControlled: true,
            backgroundColor: _panel, builder: (_) => SafeArea(child: Padding(padding: const EdgeInsets.all(18),
              child: SingleChildScrollView(child: SelectableText(result, style: const TextStyle(color: Colors.white, fontSize: 12)))))),
            child: const Text('View result', style: TextStyle(color: _cyan))),
        ],
      ]),
    );
  }
}
