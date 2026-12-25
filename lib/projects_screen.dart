import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'services/backend_api.dart';

const _bg = Color(0xFF080B12);
const _panel = Color(0xFF111827);
const _cyan = Color(0xFF00D9FF);
const _blue = Color(0xFF526BFF);
const _violet = Color(0xFF965CFF);
const _muted = Color(0xFF9298AA);

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});
  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  final List<_Project> projects = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadProjects();
  }

  Future<void> loadProjects() async {
    try {
      final rows = await Supabase.instance.client.from('projects').select()
        .order('updated_at', ascending: false);
      if (!mounted) return;
      setState(() {
        projects
          ..clear()
          ..addAll((rows as List).map((row) => _Project(
            row['id'] as String, row['name'] as String, row['description'] as String? ?? '',
            (row['status'] as String? ?? 'active'), ((row['progress'] as num?)?.toDouble() ?? 0) / 100,
            const <String>[],
          )));
        loading = false;
      });
    } catch (e) {
      if (mounted) setState(() => loading = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not load projects: $e')));
    }
  }

  void createProject() {
    final name = TextEditingController();
    final description = TextEditingController();
    showModalBottomSheet<void>(context: context, isScrollControlled: true, backgroundColor: _panel,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (sheet) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(sheet).viewInsets.bottom + 22),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Create project', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          TextField(controller: name, style: const TextStyle(color: Colors.white),
            decoration: _input('Project name', Icons.folder_outlined)),
          const SizedBox(height: 12),
          TextField(controller: description, maxLines: 3, style: const TextStyle(color: Colors.white),
            decoration: _input('What do you want to build?', Icons.notes_rounded)),
          const SizedBox(height: 16),
          SizedBox(width: double.infinity, child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _blue, padding: const EdgeInsets.symmetric(vertical: 14)),
            onPressed: () {
              final title = name.text.trim();
              if (title.isEmpty) return;
              () async {
                try {
                  final row = await Supabase.instance.client.from('projects').insert({
                    'user_id': Supabase.instance.client.auth.currentUser!.id,
                    'name': title,
                    'description': description.text.trim(),
                  }).select().single();
                  if (!mounted) return;
                  setState(() => projects.insert(0, _Project(row['id'] as String, row['name'] as String,
                    row['description'] as String? ?? '', row['status'] as String? ?? 'active', 0, const [])));
                  Navigator.pop(sheet);
                } catch (e) {
                  if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Project create failed: $e')));
                }
              }();
            }, child: const Text('Create project', style: TextStyle(color: Colors.white)))),
        ]),
      ),
    );
  }

  InputDecoration _input(String hint, IconData icon) => InputDecoration(
    hintText: hint, hintStyle: const TextStyle(color: _muted, fontSize: 13),
    prefixIcon: Icon(icon, color: _cyan, size: 20), filled: true, fillColor: const Color(0xFF0A101B),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF293A56))),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF293A56))),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _bg,
    appBar: AppBar(backgroundColor: _bg, elevation: 0, title: const Text('Projects', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      iconTheme: const IconThemeData(color: Colors.white),
      actions: [IconButton(onPressed: createProject, icon: const Icon(Icons.add_rounded, color: _cyan)), const SizedBox(width: 6)]),
    body: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 28), children: [
      const Text('Your workspaces, chats and files in one place.', style: TextStyle(color: _muted, fontSize: 13)),
      const SizedBox(height: 18),
      if (loading) const Padding(padding: EdgeInsets.all(30), child: Center(child: CircularProgressIndicator(color: _cyan))),
      if (!loading && projects.isEmpty) const Padding(padding: EdgeInsets.symmetric(vertical: 42), child: Center(child: Text('No projects yet. Create your first project.', style: TextStyle(color: _muted)))),
      for (final project in projects) _projectCard(project),
      const SizedBox(height: 10),
      OutlinedButton.icon(onPressed: createProject, icon: const Icon(Icons.add, color: _cyan),
        label: const Text('Create New Project', style: TextStyle(color: Colors.white)),
        style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFF344765)), padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)))),
    ]),
  );

  Widget _projectCard(_Project p) => Container(
    margin: const EdgeInsets.only(bottom: 14), padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFF293750)),
      boxShadow: [BoxShadow(color: _blue.withValues(alpha: .07), blurRadius: 20)]),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(width: 42, height: 42, decoration: BoxDecoration(color: const Color(0xFF10253A), borderRadius: BorderRadius.circular(13)),
          child: const Icon(Icons.folder_open_rounded, color: _cyan)),
        const SizedBox(width: 11),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(p.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 3), Text(p.status, style: const TextStyle(color: Color(0xFF42D6A0), fontSize: 11)),
        ])),
        PopupMenuButton<String>(color: const Color(0xFF1B2332), onSelected: (v) {
          if (v == 'Delete') _deleteProject(p);
          if (v == 'Rename') _rename(p);
        }, itemBuilder: (_) => ['Rename', 'Delete'].map((v) => PopupMenuItem(value: v, child: Text(v, style: const TextStyle(color: Colors.white)))).toList(),
          icon: const Icon(Icons.more_vert, color: _muted)),
      ]),
      const SizedBox(height: 12),
      Text(p.description, style: const TextStyle(color: Color(0xFFC4CDDC), fontSize: 12, height: 1.45)),
      const SizedBox(height: 14),
      ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: p.progress, minHeight: 6,
        backgroundColor: const Color(0xFF263248), valueColor: const AlwaysStoppedAnimation(_cyan))),
      const SizedBox(height: 7),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        const Text('Progress', style: TextStyle(color: _muted, fontSize: 10)),
        Text('${(p.progress * 100).round()}%', style: const TextStyle(color: _cyan, fontSize: 11, fontWeight: FontWeight.bold)),
      ]),
      const SizedBox(height: 13),
      Wrap(spacing: 7, runSpacing: 7, children: [
        _tag(Icons.chat_bubble_outline, 'Project chat'),
        _tag(Icons.description_outlined, 'Details & files'),
        _tag(Icons.checklist_rounded, 'Tasks'),
        _tag(Icons.timeline_rounded, 'Activity'),
      ]),
      const SizedBox(height: 14),
      SizedBox(width: double.infinity, child: FilledButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProjectDetailScreen(project: p))),
        style: FilledButton.styleFrom(backgroundColor: const Color(0xFF253B68), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 12)),
        child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Text('Open project'), SizedBox(width: 8), Icon(Icons.arrow_forward_rounded, size: 17)]))),
    ]),
  );

  Widget _tag(IconData icon, String label) => Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
    decoration: BoxDecoration(color: const Color(0xFF0B1422), borderRadius: BorderRadius.circular(9), border: Border.all(color: const Color(0xFF263750))),
    child: Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: 13, color: _violet), const SizedBox(width: 5),
      Text(label, style: const TextStyle(color: Color(0xFFD5DDED), fontSize: 10))]));

  void _rename(_Project p) {
    final c = TextEditingController(text: p.name);
    showDialog<void>(context: context, builder: (ctx) => AlertDialog(backgroundColor: _panel,
      title: const Text('Rename project', style: TextStyle(color: Colors.white)),
      content: TextField(controller: c, style: const TextStyle(color: Colors.white), decoration: _input('Project name', Icons.folder)),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
        TextButton(onPressed: () async {
          final value = c.text.trim();
          if (value.isEmpty) return;
          try {
            await Supabase.instance.client.from('projects').update({'name': value, 'updated_at': DateTime.now().toUtc().toIso8601String()}).eq('id', p.id);
            if (mounted) setState(() => p.name = value);
            if (ctx.mounted) Navigator.pop(ctx);
          } catch (e) {
            if (ctx.mounted) ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text('Rename failed: $e')));
          }
        }, child: const Text('Save'))]));
  }

  Future<void> _deleteProject(_Project p) async {
    try {
      await Supabase.instance.client.from('projects').delete().eq('id', p.id);
      if (mounted) setState(() => projects.remove(p));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Delete failed: $e')));
    }
  }
}

class _Project {
  _Project(this.id, this.name, this.description, this.status, this.progress, this.tasks);
  final String id;
  String name;
  final String description;
  final String status;
  final double progress;
  final List<String> tasks;
}

class ProjectDetailScreen extends StatefulWidget {
  const ProjectDetailScreen({super.key, required this.project});
  final _Project project;
  @override
  State<ProjectDetailScreen> createState() => _ProjectDetailScreenState();
}

class _ProjectDetailScreenState extends State<ProjectDetailScreen> with SingleTickerProviderStateMixin {
  late final TabController tabs = TabController(length: 4, vsync: this);
  final chat = <_ProjectChatMessage>[];
  bool chatLoading = true;
  final input = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProjectChat();
  }

  Future<void> _loadProjectChat() async {
    try {
      final rows = await Supabase.instance.client.from('project_messages').select('role,content')
        .eq('project_id', widget.project.id).order('created_at');
      if (mounted) setState(() { chat.addAll((rows as List).map((row) => _ProjectChatMessage(row['role'] as String, row['content'] as String))); chatLoading = false; });
    } catch (_) {
      if (mounted) setState(() => chatLoading = false);
    }
  }

  @override
  void dispose() { tabs.dispose(); input.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _bg,
    appBar: AppBar(backgroundColor: _bg, iconTheme: const IconThemeData(color: Colors.white), title: Text(widget.project.name,
      maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold))),
    body: Column(children: [
      Container(margin: const EdgeInsets.fromLTRB(16, 4, 16, 12), padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFF293750))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [const Icon(Icons.folder_open, color: _cyan), const SizedBox(width: 9), Expanded(child: Text(widget.project.status.toUpperCase(),
            style: const TextStyle(color: Color(0xFF42D6A0), fontWeight: FontWeight.bold, fontSize: 11))),
            Text('${(widget.project.progress * 100).round()}%', style: const TextStyle(color: _cyan, fontWeight: FontWeight.bold))]),
          const SizedBox(height: 8), Text(widget.project.description, style: const TextStyle(color: Color(0xFFBBC6D8), fontSize: 12)),
        ])),
      TabBar(controller: tabs, isScrollable: true, indicatorColor: _cyan, labelColor: _cyan, unselectedLabelColor: _muted,
        tabs: const [Tab(icon: Icon(Icons.chat_bubble_outline, size: 17), text: 'Chat'), Tab(icon: Icon(Icons.info_outline, size: 17), text: 'Details'),
          Tab(icon: Icon(Icons.checklist, size: 17), text: 'Tasks'), Tab(icon: Icon(Icons.folder_copy_outlined, size: 17), text: 'Files')]),
      Expanded(child: TabBarView(controller: tabs, children: [_chatTab(), _detailsTab(), _tasksTab(), _filesTab()])),
    ]),
  );

  Widget _chatTab() => Column(children: [
    Expanded(child: chatLoading ? const Center(child: CircularProgressIndicator(color: _cyan)) : chat.isEmpty ? const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.forum_outlined, color: _cyan, size: 34), SizedBox(height: 10),
      Text('Project conversation', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      SizedBox(height: 4), Text('Messages here stay inside this project.', style: TextStyle(color: _muted, fontSize: 11)),
    ])) : ListView.builder(padding: const EdgeInsets.all(16), itemCount: chat.length, itemBuilder: (_, i) => Align(
      alignment: chat[i].role == 'user' ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(margin: const EdgeInsets.only(bottom: 9), padding: const EdgeInsets.all(12),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * .86),
        decoration: BoxDecoration(color: chat[i].role == 'user' ? const Color(0xFF14233A) : const Color(0xFF171522), borderRadius: BorderRadius.circular(15)),
        child: Text(chat[i].content, style: const TextStyle(color: Colors.white)))))),
    Padding(padding: const EdgeInsets.fromLTRB(12, 8, 12, 14), child: Row(children: [
      Expanded(child: TextField(controller: input, style: const TextStyle(color: Colors.white), decoration: InputDecoration(
        hintText: 'Message this project...', hintStyle: const TextStyle(color: _muted, fontSize: 12), filled: true, fillColor: _panel,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(22), borderSide: BorderSide.none)))),
      IconButton(onPressed: () async {
        final content = input.text.trim();
        if (content.isEmpty) return;
        input.clear();
        try {
          final row = await Supabase.instance.client.from('project_messages').insert({
            'project_id': widget.project.id, 'user_id': Supabase.instance.client.auth.currentUser!.id, 'role': 'user', 'content': content,
          }).select('content').single();
          if (mounted) setState(() => chat.add(_ProjectChatMessage('user', row['content'] as String)));
          final job = await MjkAiBackend.instance.createJob(content, projectId: widget.project.id);
          if (mounted) setState(() => chat.add(_ProjectChatMessage('assistant', 'MJKAI: Waiting in the queue…')));
          final result = await MjkAiBackend.instance.waitForJob(job['id'] as String, onUpdate: (jobState) {
            if (!mounted) return;
            final stage = (jobState['status'] as String? ?? 'queued').toLowerCase();
            final label = switch (stage) {
              'planning' => 'Planning this project task…',
              'coding' => 'Working on the project…',
              'reviewing' => 'Reviewing the result…',
              'completed' => 'Finishing up…',
              'failed' => 'The task failed.',
              _ => 'Waiting in the queue…',
            };
            setState(() {
              final pending = chat.lastIndexWhere((m) => m.content.startsWith('MJKAI: '));
              if (pending >= 0) chat[pending] = _ProjectChatMessage('assistant', 'MJKAI: $label');
            });
          });
          final answer = result['result'] as String? ?? 'Task completed.';
          await Supabase.instance.client.from('project_messages').insert({
            'project_id': widget.project.id, 'user_id': Supabase.instance.client.auth.currentUser!.id, 'role': 'assistant', 'content': answer,
            'metadata': {'job_id': job['id']},
          });
          if (mounted) setState(() {
            final pending = chat.lastIndexWhere((m) => m.content.startsWith('MJKAI: '));
            if (pending >= 0) chat[pending] = _ProjectChatMessage('assistant', answer); else chat.add(_ProjectChatMessage('assistant', answer));
          });
        } catch (e) {
          if (mounted) {
            setState(() {
              final pending = chat.lastIndexWhere((m) => m.content.startsWith('MJKAI: '));
              if (pending >= 0) {
                chat[pending] = _ProjectChatMessage('assistant', 'I could not finish this request: $e');
              } else {
                chat.add(_ProjectChatMessage('assistant', 'I could not finish this request: $e'));
              }
            });
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Project request failed: $e')));
          }
        }
      }, icon: const Icon(Icons.send_rounded, color: _cyan)),
    ])),
  ]);

  Widget _detailsTab() => ListView(padding: const EdgeInsets.all(16), children: [
    _info('Project name', widget.project.name, Icons.folder_outlined),
    _info('Description', widget.project.description, Icons.notes_rounded),
    _info('Status', widget.project.status, Icons.circle, color: const Color(0xFF42D6A0)),
    _info('Progress', '${(widget.project.progress * 100).round()}%', Icons.insights_rounded),
    _info('Workspace', 'Private project workspace', Icons.lock_outline),
    _info('Activity', 'Project changes and updates will appear here.', Icons.history),
  ]);

  Widget _tasksTab() => FutureBuilder<List<Map<String, dynamic>>>(
    future: MjkAiBackend.instance.getJobs(projectId: widget.project.id),
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: _cyan));
      if (snapshot.hasError) return Center(child: Text('Could not load project tasks: ${snapshot.error}', style: const TextStyle(color: _muted)));
      final tasks = snapshot.data ?? const <Map<String, dynamic>>[];
      if (tasks.isEmpty) return const Center(child: Text('No tasks in this project yet.', style: TextStyle(color: _muted)));
      return ListView(padding: const EdgeInsets.all(16), children: [
        const Text('Project tasks', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 10),
        for (final task in tasks) _info(
          task['prompt'] as String? ?? 'MJKAI task',
          (task['status'] as String? ?? 'queued').toUpperCase(),
          Icons.task_alt_rounded,
          color: (task['status'] == 'completed') ? const Color(0xFF42D6A0) : _cyan,
        ),
      ]);
    },
  );

  Widget _filesTab() => ListView(padding: const EdgeInsets.all(16), children: [
    _info('Project files', 'Documents, code and attachments will be stored here when storage is connected.', Icons.folder_copy_outlined),
    _info('Upload files', 'File upload needs the Android storage and picker setup; not enabled yet.', Icons.upload_file),
  ]);

  Widget _info(String title, String value, IconData icon, {Color color = _cyan}) => Container(
    margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: _panel, borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFF293750))),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(icon, color: color, size: 19), const SizedBox(width: 11),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12)),
        const SizedBox(height: 4), Text(value, style: const TextStyle(color: _muted, fontSize: 11, height: 1.4))]))]),
  );
}


class _ProjectChatMessage {
  const _ProjectChatMessage(this.role, this.content);
  final String role;
  final String content;
}
