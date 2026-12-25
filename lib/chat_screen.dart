import 'package:flutter/material.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _composer = TextEditingController();
  final List<String> _messages = [];
  void _send() {
    final value = _composer.text.trim();
    if (value.isEmpty) return;
    setState(() { _messages.add(value); _composer.clear(); });
  }
  @override
  void dispose() { _composer.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    const cyan = Color(0xFF43D5F2);
    return Scaffold(
      backgroundColor: const Color(0xFF090D19),
      appBar: AppBar(
        backgroundColor: const Color(0xFF10172A), elevation: 0,
        leading: IconButton(onPressed: () {}, icon: const Icon(Icons.menu_rounded, color: Colors.white)),
        title: const Row(children: [
          Text('MJ KAI', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, letterSpacing: 1.4, fontSize: 17)),
          SizedBox(width: 9),
          DecoratedBox(decoration: BoxDecoration(color: Color(0xFF123D42), borderRadius: BorderRadius.all(Radius.circular(20))),
            child: Padding(padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4), child: Text('ONLINE', style: TextStyle(color: cyan, fontSize: 9, fontWeight: FontWeight.bold)))),
        ]),
        actions: [IconButton(onPressed: () {}, icon: const Icon(Icons.more_vert, color: Colors.white70))],
      ),
      body: Column(children: [
        Expanded(child: _messages.isEmpty
          ? Center(child: Padding(padding: const EdgeInsets.all(26), child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(width: 68, height: 68, decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22), gradient: const LinearGradient(colors: [Color(0xFF176D9D), Color(0xFF7551C9)]),
                boxShadow: [BoxShadow(color: cyan.withValues(alpha: .18), blurRadius: 25, spreadRadius: 2)]),
                child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 32)),
              const SizedBox(height: 22),
              const Text('How can I help you?', style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w700)),
              const SizedBox(height: 9),
              const Text('Ask me anything. Let’s get something done.', textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF9AA8BF), fontSize: 13)),
              const SizedBox(height: 25),
              Wrap(spacing: 9, runSpacing: 10, alignment: WrapAlignment.center, children: [
                _suggestion('✦  Explain a topic'), _suggestion('⌘  Help me code'), _suggestion('✎  Write something'),
              ]),
            ])))
          : ListView.builder(padding: const EdgeInsets.all(18), itemCount: _messages.length, itemBuilder: (context, i) => Align(
              alignment: Alignment.centerRight, child: Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(14),
                constraints: const BoxConstraints(maxWidth: 290), decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF176D9D), Color(0xFF5546A8)]),
                  borderRadius: BorderRadius.circular(17)), child: Text(_messages[i], style: const TextStyle(color: Colors.white)))))),
        Container(padding: const EdgeInsets.fromLTRB(14, 10, 14, 18), decoration: const BoxDecoration(
          color: Color(0xFF10172A), border: Border(top: BorderSide(color: Color(0xFF26334B)))),
          child: Row(children: [
            IconButton(onPressed: () {}, icon: const Icon(Icons.add_circle_outline, color: Color(0xFF91A1BB))),
            Expanded(child: Container(decoration: BoxDecoration(color: const Color(0xFF192238), borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFF34435E))), child: TextField(controller: _composer, style: const TextStyle(color: Colors.white),
              minLines: 1, maxLines: 4, decoration: const InputDecoration(hintText: 'Message MjKAI...', hintStyle: TextStyle(color: Color(0xFF7887A0)),
                border: InputBorder.none, contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 12))))),
            const SizedBox(width: 8),
            Container decoration: const BoxDecoration(shape: BoxShape.circle, gradient: LinearGradient(colors: [Color(0xFF16A7D5), Color(0xFF7651D7)]),
              boxShadow: [BoxShadow(color: Color(0x443CBDEB), blurRadius: 12)]),
              child: IconButton(onPressed: _send, icon: const Icon(Icons.arrow_upward_rounded, color: Colors.white)),
          ])),
      ]),
    );
  }

  Widget _suggestion(String label) => Container(padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
    decoration: BoxDecoration(color: const Color(0xFF151E32), borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFF35445F))),
    child: Text(label, style: const TextStyle(color: Color(0xFFC6D4EA), fontSize: 11)));
}
