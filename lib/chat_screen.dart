import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'package:share_plus/share_plus.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:record/record.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'services/backend_api.dart';
import 'live_camera_screen.dart';
import 'ai_models_screen.dart';
import 'memory_screen.dart';
import 'profile_screen.dart';
import 'plugins_screen.dart';
import 'settings_screen.dart';
import 'local_ai_screen.dart';
import 'cloud_ai_screen.dart';
import 'tasks_automation_screen.dart';
import 'projects_screen.dart';
import 'mjkai_logo.dart';
import 'pin_lock_screen.dart';

const bg = Color(0xFF000000), panel = Color(0xFF090B0F), violet = Color(0xFF7C5CFF), cyan = Color(0xFFF5C85C), pink = Color(0xFF38BDF8), muted = Color(0xFF9B96A8);

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatMessage {
  _ChatMessage(this.text, this.user, {this.pluginRequest}) : time = DateTime.now();
  String text;
  final bool user;
  final String? pluginRequest;
  final DateTime time;
}

class _ChatScreenState extends State<ChatScreen> with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final composer = TextEditingController();
  final focus = FocusNode();
  final scroll = ScrollController();
  final messages = <_ChatMessage>[];
  final TextEditingController historySearch = TextEditingController();
  final FocusNode historySearchFocus = FocusNode();
  List<Map<String, dynamic>> historyJobs = [];
  late final AnimationController glow;
  Timer? silenceTimer;
  Timer? wakeRestartTimer;
  bool wakeWordEnabled = false;
  bool wakeListening = false;
  bool _appInForeground = true;
  bool voiceListenArmed = false;
  bool voiceInputSubmitting = false;
  Timer? voiceListenRestartTimer;
  final stt.SpeechToText speech = stt.SpeechToText();
  final FlutterTts tts = FlutterTts();
  final AudioRecorder bargeInRecorder = AudioRecorder();
  StreamSubscription<Uint8List>? bargeInPcmSubscription;
  StreamSubscription<Amplitude>? bargeInAmplitudeSubscription;
  int _bargeInVoiceFrames = 0;
  bool _bargeInTriggered = false;
  RealtimeChannel? realtimeChannel;
  bool speechReady = false;
  String? speechLocaleId;
  String? speechLocaleName;
  bool speakNextReply = false;
  bool voiceConversationMode = false;
  String responseLanguage = 'Roman Urdu';
  bool listening = false, editing = false, drawerOpen = false;
  int? editingIndex;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    glow = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
    composer.addListener(() { if (mounted) setState(() {}); });
    unawaited(_loadHistory());
    unawaited(_loadResponseLanguage());
    unawaited(_loadWakeWordPreference());
    _subscribeRealtime();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _appInForeground = true;
      if (wakeWordEnabled && !voiceConversationMode) unawaited(_startWakeWordListener());
      return;
    }
    _appInForeground = false;
    wakeRestartTimer?.cancel();
    if (wakeListening) {
      wakeListening = false;
      unawaited(speech.stop());
    }
    if (voiceConversationMode) unawaited(stopVoice());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    silenceTimer?.cancel();
    wakeRestartTimer?.cancel();
    voiceListenRestartTimer?.cancel();
    voiceListenArmed = false;
    voiceInputSubmitting = false;
    speech.stop();
    tts.stop();
    unawaited(_disposeBargeInRecorder());
    if (realtimeChannel != null) { unawaited(Supabase.instance.client.removeChannel(realtimeChannel!)); }
    glow.dispose(); composer.dispose(); historySearch.dispose(); historySearchFocus.dispose(); focus.dispose(); scroll.dispose(); super.dispose();
  }

  Future<void> _loadResponseLanguage() async {
    final saved = Supabase.instance.client.auth.currentUser?.userMetadata?['response_language'];
    if (saved is String && (saved == 'English' || saved == 'Roman Urdu') && mounted) {
      setState(() => responseLanguage = saved);
    }
  }

  Future<void> _loadWakeWordPreference() async {
    final saved = Supabase.instance.client.auth.currentUser?.userMetadata?['voice_wake_enabled'];
    if (saved == true && mounted) {
      setState(() => wakeWordEnabled = true);
      await _startWakeWordListener();
    }
  }

  Future<void> _toggleWakeWord() async {
    final next = !wakeWordEnabled;
    setState(() => wakeWordEnabled = next);
    wakeRestartTimer?.cancel();
    try {
      await Supabase.instance.client.auth.updateUser(
        UserAttributes(data: {'voice_wake_enabled': next}),
      );
    } catch (_) {
      if (mounted) snack('Wake phrase preference could not be saved.');
    }
    if (next) {
      await _startWakeWordListener();
      if (mounted) snack('Hey MJKAI wake phrase enabled while the app is open.');
    } else {
      wakeListening = false;
      await speech.stop();
      if (mounted) snack('Wake phrase disabled.');
    }
  }

  void _scheduleVoiceListenRestart() {
    if (!voiceConversationMode || voiceInputSubmitting || !mounted) return;
    voiceListenArmed = false;
    voiceListenRestartTimer?.cancel();
    voiceListenRestartTimer = Timer(const Duration(milliseconds: 350), () {
      if (voiceConversationMode && !voiceInputSubmitting && mounted) {
        unawaited(_listenForBargeIn());
      }
    });
  }

  void _scheduleWakeRestart() {
    if (!wakeWordEnabled || voiceConversationMode || !mounted) return;
    wakeRestartTimer?.cancel();
    wakeRestartTimer = Timer(const Duration(milliseconds: 650), _startWakeWordListener);
  }

  Future<void> _startWakeWordListener() async {
    if (!wakeWordEnabled || voiceConversationMode || wakeListening || !_appInForeground || !mounted) return;
    try {
      if (!speechReady) {
        speechReady = await speech.initialize(
          onStatus: (status) {
            if (status == 'done' || status == 'notListening') {
              wakeListening = false;
              _scheduleWakeRestart();
              if (voiceConversationMode && voiceListenArmed && !voiceInputSubmitting) _scheduleVoiceListenRestart();
            }
          },
          onError: (_) {
            wakeListening = false;
            _scheduleWakeRestart();
          },
        );
      }
      if (!speechReady) {
        wakeListening = false;
        if (mounted) {
          setState(() => wakeWordEnabled = false);
          unawaited(Supabase.instance.client.auth.updateUser(UserAttributes(data: {'voice_wake_enabled': false})));
          snack('Speech recognition is unavailable; wake phrase was turned off.');
        }
        return;
      }
      if (!wakeWordEnabled || voiceConversationMode || !mounted) return;
      wakeListening = true;
      await speech.listen(
        localeId: speechLocaleId ?? (await speech.systemLocale())?.localeId,
        listenFor: const Duration(seconds: 50),
        pauseFor: const Duration(seconds: 4),
        partialResults: true,
        onResult: (result) {
          if (!mounted || !wakeWordEnabled || voiceConversationMode || !result.finalResult) return;
          final recognized = result.recognizedWords.trim();
          final normalized = recognized.toLowerCase().replaceAll(RegExp(r'[^a-z0-9 ]'), ' ');
          final wakeMatch = normalized.contains('hey mjkai') ||
              normalized.contains('hey mjk ai') ||
              normalized.contains('hello mjkai') ||
              normalized.contains('hey em jay kay eye');
          if (!wakeMatch) {
            wakeListening = false;
            unawaited(speech.stop());
            _scheduleWakeRestart();
            return;
          }
          wakeListening = false;
          voiceConversationMode = true;
          speakNextReply = true;
          final command = recognized.replaceFirst(
            RegExp(r'^(hey|hello)\s+(mjkai|mjk\s+ai|em jay kay eye)[, ]*', caseSensitive: false),
            '',
          ).trim();
          unawaited(Future<void>(() async {
            await speech.stop();
            if (!mounted || !voiceConversationMode) return;
            if (command.isNotEmpty) {
              composer.text = command;
              send();
            } else {
              await startVoice();
            }
          }));
        },
      );
    } catch (_) {
      wakeListening = false;
      if (mounted) {
        setState(() => wakeWordEnabled = false);
        snack('Wake phrase is unavailable on this device.');
      }
    }
  }

  Future<void> _loadHistory() async {
    try {
      final jobs = await MjkAiBackend.instance.getJobs();
      if (mounted) setState(() => historyJobs = jobs);
    } catch (_) {
      // Keep the drawer usable when history is temporarily unavailable.
    }
  }

  void _subscribeRealtime() {
    final client = Supabase.instance.client;
    realtimeChannel = client.channel('mjkai-live-${client.auth.currentUser?.id ?? 'guest'}')
      .onPostgresChanges(event: PostgresChangeEvent.all, schema: 'public', table: 'jobs',
        callback: (_) { unawaited(_loadHistory()); })
      .onPostgresChanges(event: PostgresChangeEvent.all, schema: 'public', table: 'notifications',
        callback: (_) { if (mounted) snack('MjkAI update received'); })
      .onPostgresChanges(event: PostgresChangeEvent.all, schema: 'public', table: 'secrets_requests',
        callback: (_) { if (mounted) snack('A secret request status changed'); })
      .subscribe();
  }

  Future<void> _deleteHistoryJob(Map<String, dynamic> job) async {
    final jobId = job['id']?.toString();
    if (jobId == null || jobId.isEmpty) {
      snack('This history item has no valid ID.');
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF211B30),
        title: const Text('Delete this chat history?', style: TextStyle(color: Colors.white)),
        content: const Text('This permanently deletes the selected task and its saved messages.', style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete', style: TextStyle(color: Colors.redAccent))),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      await MjkAiBackend.instance.deleteJob(jobId);
      if (mounted) {
        setState(() {
          historyJobs.removeWhere((item) => item['id']?.toString() == jobId);
        });
      }
      await _loadHistory();
      if (mounted) snack('Chat history deleted.');
    } catch (error) {
      if (mounted) snack('Could not delete chat history: $error');
    }
  }

  void _openHistoryJob(Map<String, dynamic> job) {
    final prompt = job['prompt'] as String? ?? '';
    final result = job['result'] as String? ?? job['error'] as String? ??
        'This task is ${job['status'] ?? 'in progress'}.';
    setState(() {
      drawerOpen = false;
      messages
        ..clear()
        ..add(_ChatMessage(prompt, true))
        ..add(_ChatMessage(result, false));
    });
  }

  Future<void> _historyMenuAction(Map<String, dynamic> job, String action) async {
    final prompt = job['prompt'] as String? ?? '';
    final result = job['result'] as String? ?? job['error'] as String? ?? '';
    if (action == 'open') {
      _openHistoryJob(job);
    } else if (action == 'copy') {
      await Clipboard.setData(ClipboardData(text: prompt));
      if (mounted) snack('Prompt copied');
    } else if (action == 'share') {
      await Share.share('MjkAI task:\n\n$prompt\n\n$result');
    } else if (action == 'delete') {
      await _deleteHistoryJob(job);
    }
  }

  void snack(String s) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(s), backgroundColor: const Color(0xFF29223D), behavior: SnackBarBehavior.floating));

  void send() {
    final value = composer.text.trim();
    final shouldSubmit = !editing;
    if (value.isEmpty) return;
    setState(() {
      if (editing && editingIndex != null) {
        messages[editingIndex!].text = value; editing = false; editingIndex = null;
      } else {
        messages.add(_ChatMessage(value, true));
        final lower = value.toLowerCase();
        final plugin = lower.contains('github') ? 'GitHub' :
          (lower.contains('google drive') || lower.contains('drive')) ? 'Google Drive' :
          lower.contains('web search') ? 'Web Search' :
          lower.contains('automation') ? 'Automation' : null;
        if (plugin != null && (lower.contains('connect') || lower.contains('jod') || lower.contains('link'))) {
          messages.add(_ChatMessage('Bilkul! $plugin connect karne ke liye aapki permission zaroori hai. Neeche connection request review karke approve karein.', false, pluginRequest: plugin));
        }
      }
      composer.clear();
    });
    focus.unfocus();
    if (shouldSubmit) {
      if (voiceConversationMode) speakNextReply = true;
      _submitPromptToBackend(value);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scroll.hasClients) scroll.animateTo(scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    });
  }

  bool _isBackgroundTask(String prompt) {
    final value = prompt.toLowerCase();
    return RegExp(r'\b(build|create an app|make an app|code|coding|program|repository|github|deploy|deployment|apk|fix this bug|debug|implement|project|bana do|banao|banana hai|banani hai|theek karo|theek kar do|repair|website)\b').hasMatch(value);
  }

  Future<void> _submitPromptToBackend(String prompt) async {
    final previousLanguage = responseLanguage;
    final lowerPrompt = prompt.toLowerCase();
    if (RegExp(r'\b(english mein baat karo|speak in english|switch to english|reply in english)\b').hasMatch(lowerPrompt)) {
      responseLanguage = 'English';
    } else if (RegExp(r'\b(roman urdu mein baat karo|urdu mein baat karo|wapis roman urdu|back to roman urdu)\b').hasMatch(lowerPrompt)) {
      responseLanguage = 'Roman Urdu';
    }
    if (responseLanguage != previousLanguage) {
      try {
        await Supabase.instance.client.auth.updateUser(
          UserAttributes(data: {'response_language': responseLanguage}),
        );
      } catch (_) {
        if (mounted) snack('Language preference could not be saved to your account.');
      }
    }
    final languageInstruction = responseLanguage == 'English'
        ? 'Reply in English unless the user explicitly asks to change language.'
        : 'Reply only in Roman Urdu (Urdu written using Latin letters), even if the user speaks Hindi, Urdu, or another language. Keep using Roman Urdu until the user explicitly says: English mein baat karo. Do not reply in Devanagari or Urdu script.';
    final responseStyle = Supabase.instance.client.auth.currentUser?.userMetadata?['response_style'] as String? ?? 'Balanced';
    final styleInstruction = switch (responseStyle) {
      'Concise' => 'Keep the answer concise and focused.',
      'Detailed' => 'Give a detailed, well-structured answer with useful steps.',
      _ => 'Use a balanced amount of detail.',
    };
    final instructedPrompt = '$languageInstruction $styleInstruction\\n\\nUser: $prompt';
    final history = messages
        .where((m) => m.text.isNotEmpty && m.text != 'Thinking…')
        .toList()
        .reversed
        .skip(1)
        .take(12)
        .toList()
        .reversed
        .map((m) => <String, String>{
              'role': m.user ? 'user' : 'assistant',
              'content': m.text,
            })
        .toList();
    final pending = _ChatMessage('Thinking…', false);
    if (mounted) setState(() => messages.add(pending));
    try {
      if (_isBackgroundTask(prompt)) {
        final job = await MjkAiBackend.instance.createJob(prompt);
        final result = await MjkAiBackend.instance.waitForJob(
          job['id'] as String,
          onUpdate: (jobState) {
            if (!mounted) return;
            final stage = (jobState['status'] as String? ?? 'queued').toLowerCase();
            final label = switch (stage) {
              'planning' => 'Planning…',
              'coding' => 'Working…',
              'reviewing' => 'Checking…',
              'completed' => 'Finishing…',
              'failed' => 'Task failed.',
              _ => 'Queued…',
            };
            setState(() => pending.text = label);
          },
        );
        if (mounted) {
          setState(() => pending.text = result['result'] as String? ?? 'Task completed.');
          if (speakNextReply) {
            speakNextReply = false;
            _speakMessage(messages.indexOf(pending));
          }
        }
      } else {
        await for (final delta in MjkAiBackend.instance.sendChatMessageStream(instructedPrompt, history: history)) {
          if (!mounted) break;
          setState(() {
            if (pending.text == 'Thinking…') pending.text = '';
            pending.text += delta;
          });
        }
        if (mounted) {
          setState(() {
            pending.text = pending.text
                .replaceAll(RegExp(r'^#{1,6}\s*', multiLine: true), '')
                .replaceAll(RegExp(r'\n{3,}'), '\n\n')
                .trim();
            if (pending.text.isEmpty) pending.text = 'MjkAI ne khali jawab bheja. Dobara koshish karein.';
          });
          if (speakNextReply) { speakNextReply = false; _speakMessage(messages.indexOf(pending)); }
        }
      }
    } catch (e) {
      if (mounted) setState(() => pending.text = 'MjkAI se rabta nahi ho saka: $e');
    }
  }

  void newChat() {
    voiceConversationMode = false;
    speakNextReply = false;
    voiceListenArmed = false;
    voiceInputSubmitting = false;
    voiceListenRestartTimer?.cancel();
    wakeListening = false;
    wakeRestartTimer?.cancel();
    unawaited(tts.stop());
    unawaited(_stopBargeInMonitor());
    unawaited(speech.stop());
    setState(() { messages.clear(); composer.clear(); editing = false; editingIndex = null; listening = false; });
    silenceTimer?.cancel();
    focus.unfocus();
    if (wakeWordEnabled) _scheduleWakeRestart();
  }

  Future<void> startVoice() async {
    wakeRestartTimer?.cancel();
    voiceListenRestartTimer?.cancel();
    voiceInputSubmitting = false;
    voiceListenArmed = false;
    if (wakeListening) { wakeListening = false; await speech.stop(); }
    focus.unfocus();
    voiceConversationMode = true;
    speakNextReply = true;
    try {
      await tts.stop();
      if (!mounted) return;
      if (!speechReady) {
        speechReady = await speech.initialize(
          onStatus: (status) {
            if (!mounted) return;
            if ((status == 'done' || status == 'notListening') && listening) {
              setState(() => listening = false);
            }
            if (wakeWordEnabled && !voiceConversationMode) _scheduleWakeRestart();
            if (voiceConversationMode && voiceListenArmed && !voiceInputSubmitting) _scheduleVoiceListenRestart();
          },
          onError: (error) {
            if (!mounted) return;
            setState(() => listening = false);
            final code = error.errorMsg.toLowerCase();
            final isSilenceTimeout = code.contains('speech_timeout') ||
                code.contains('no_match') || code.contains('no speech');
            if (voiceConversationMode && isSilenceTimeout) {
              // Android SpeechRecognizer reports error_speech_timeout when
              // the user pauses or says nothing. Keep voice chat armed.
              voiceListenArmed = true;
              _scheduleVoiceListenRestart();
              return;
            }
            if (voiceConversationMode && (code.contains('client') || code.contains('busy'))) {
              _scheduleVoiceListenRestart();
              return;
            }
            snack(isSilenceTimeout
                ? 'Awaaz sunai nahi di. Dobara boliye.'
                : 'Microphone error: ${error.errorMsg}');
          },
        );
      }
      if (!speechReady) {
        voiceConversationMode = false;
        speakNextReply = false;
        voiceListenArmed = false;
        voiceInputSubmitting = false;
        if (mounted) {
          setState(() => listening = false);
          snack('Microphone start nahi hua. Android Settings > Apps > MjkAI > Permissions mein Microphone allow karein, aur Google Speech Services update karein.');
        }
        return;
      }
      final systemLocale = await speech.systemLocale();
      voiceInputSubmitting = false;
      voiceListenArmed = true;
      setState(() => listening = true);
      await speech.listen(
        localeId: speechLocaleId ?? systemLocale?.localeId,
        listenFor: const Duration(seconds: 55),
        pauseFor: const Duration(seconds: 4),
        partialResults: true,
        cancelOnError: false,
        listenMode: stt.ListenMode.dictation,
        onResult: (result) {
          if (!mounted) return;
          composer.text = result.recognizedWords;
          if (result.finalResult && composer.text.trim().isNotEmpty) {
            voiceListenArmed = false;
            voiceInputSubmitting = true;
            speech.stop();
            setState(() => listening = false);
            send();
          }
        },
      );
    } catch (e) {
      voiceConversationMode = false;
      voiceListenArmed = false;
      voiceInputSubmitting = false;
      speakNextReply = false;
      await speech.stop();
      if (mounted) {
        setState(() => listening = false);
        snack('Voice start nahi ho saki: $e');
      }
    }
  }

  Future<void> _chooseSpeechLocale() async {
    try {
      if (!speechReady) {
        speechReady = await speech.initialize(
          onStatus: (status) {
            if (!mounted) return;
            if ((status == 'done' || status == 'notListening') && listening) {
              setState(() => listening = false);
            }
          },
          onError: (error) {
            if (mounted) {
              setState(() => listening = false);
              snack('Speech recognition error: ' + error.errorMsg);
            }
          },
        );
      }
      if (!speechReady) {
        if (mounted) snack('Speech recognition is not available on this device.');
        return;
      }
      final locales = await speech.locales();
      if (!mounted) return;
      await showModalBottomSheet<void>(
        context: context,
        backgroundColor: const Color(0xFF17131F),
        isScrollControlled: true,
        builder: (sheetContext) => SafeArea(
          child: SizedBox(
            height: MediaQuery.of(sheetContext).size.height * 0.7,
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.all(18),
                  child: Text('Speech input language',
                    style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
                ),
                ListTile(
                  leading: const Icon(Icons.settings_voice, color: Color(0xFFBBA5F2)),
                  title: const Text('Use device language', style: TextStyle(color: Colors.white)),
                  trailing: speechLocaleId == null ? const Icon(Icons.check, color: Colors.greenAccent) : null,
                  onTap: () {
                    setState(() { speechLocaleId = null; speechLocaleName = null; });
                    Navigator.pop(sheetContext);
                  },
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: locales.length,
                    itemBuilder: (context, index) {
                      final locale = locales[index];
                      return ListTile(
                        title: Text(locale.name, style: const TextStyle(color: Colors.white)),
                        subtitle: Text(locale.localeId, style: const TextStyle(color: Colors.white54, fontSize: 11)),
                        trailing: speechLocaleId == locale.localeId
                            ? const Icon(Icons.check, color: Colors.greenAccent)
                            : null,
                        onTap: () {
                          setState(() {
                            speechLocaleId = locale.localeId;
                            speechLocaleName = locale.name;
                          });
                          Navigator.pop(sheetContext);
                          snack('Speech language: ' + locale.name);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    } catch (e) {
      if (mounted) snack('Could not load speech languages: $e');
    }
  }

  Future<void> stopVoice({bool sendText = false}) async {
    voiceConversationMode = false;
    speakNextReply = false;
    voiceListenArmed = false;
    voiceInputSubmitting = false;
    voiceListenRestartTimer?.cancel();
    silenceTimer?.cancel();
    await tts.stop();
    await _stopBargeInMonitor();
    await speech.stop();
    if (!mounted) return;
    setState(() => listening = false);
    if (!sendText || composer.text.trim().isEmpty) speakNextReply = false;
    if (!sendText) composer.clear();
    if (sendText && composer.text.trim().isNotEmpty) send();
    if (wakeWordEnabled && _appInForeground) unawaited(_startWakeWordListener());
  }

  Future<void> _copyMessage(int i) async {
    await Clipboard.setData(ClipboardData(text: messages[i].text));
    if (mounted) snack('Message copied');
  }

  Future<void> _shareMessage(int i) async {
    await Share.share(messages[i].text);
  }

  String _voiceLocaleFor(String text) {
    if (RegExp(r'\b(mera|meri|mujhe|kya|hai|hain|kaun|kaise|aap|tum|mein|nahi|nahin|aur|banaya|theek|karna|karo)\b', caseSensitive: false).hasMatch(text)) return 'ur-PK';
    if (RegExp(r'[\u0600-\u06FF]').hasMatch(text)) {
      return RegExp(r'[ٹڈڑںھہچژگپ]').hasMatch(text) ? 'ur-PK' : 'ar-SA';
    }
    if (RegExp(r'[\u0900-\u097F]').hasMatch(text)) return 'hi-IN';
    if (RegExp(r'[\u0980-\u09FF]').hasMatch(text)) return 'bn-BD';
    if (RegExp(r'[\u0A00-\u0A7F]').hasMatch(text)) return 'pa-IN';
    if (RegExp(r'[\u4E00-\u9FFF]').hasMatch(text)) return 'zh-CN';
    if (RegExp(r'[\u3040-\u30FF]').hasMatch(text)) return 'ja-JP';
    return 'en-US';
  }


  /// Keep the microphone armed during spoken replies so a new utterance
  /// interrupts playback and becomes the next message.
  Future<void> _listenForBargeIn() async {
    try {
      voiceListenArmed = false;
      await speech.stop();
      if (!voiceConversationMode || !mounted) return;
      voiceInputSubmitting = false;
      voiceListenArmed = true;
      await speech.listen(
        localeId: speechLocaleId ?? (await speech.systemLocale())?.localeId,
        listenFor: const Duration(seconds: 55),
        pauseFor: const Duration(seconds: 2),
        partialResults: true,
        cancelOnError: false,
        onResult: (result) {
          if (!mounted || !voiceConversationMode) return;
          final words = result.recognizedWords.trim();
          if (words.isEmpty) return;
          // First partial recognition means the user is interrupting the reply.
          composer.text = words;
          unawaited(tts.stop());
          if (result.finalResult) {
            voiceListenArmed = false;
            voiceInputSubmitting = true;
            unawaited(speech.stop());
            setState(() => listening = false);
            send();
          }
        },
      );
      if (mounted && voiceConversationMode) setState(() => listening = true);
    } catch (_) {
      voiceListenArmed = false;
      if (mounted) setState(() => listening = false);
    }
  }

  Future<void> _startBargeInMonitor() async {
    _bargeInTriggered = false;
    _bargeInVoiceFrames = 0;
    try {
      if (!await bargeInRecorder.hasPermission()) return;
      final pcm = await bargeInRecorder.startStream(const RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: 16000,
        numChannels: 1,
        echoCancel: true,
        noiseSuppress: true,
        audioInterruption: AudioInterruptionMode.none,
        androidConfig: AndroidRecordConfig(
          audioSource: AndroidAudioSource.voiceCommunication,
          audioManagerMode: AudioManagerMode.modeInCommunication,
        ),
      ));
      // Keep the PCM stream drained; amplitude monitoring is used only for VAD.
      bargeInPcmSubscription = pcm.listen((_) {});
      bargeInAmplitudeSubscription = bargeInRecorder
          .onAmplitudeChanged(const Duration(milliseconds: 180))
          .listen((amplitude) {
        if (!voiceConversationMode || _bargeInTriggered) return;
        // AEC/noise suppression reduce speaker echo before this threshold.
        if (amplitude.current > -30) {
          _bargeInVoiceFrames++;
        } else {
          _bargeInVoiceFrames = 0;
        }
        if (_bargeInVoiceFrames >= 3) {
          _bargeInTriggered = true;
          unawaited(_handleBargeIn());
        }
      });
    } catch (_) {
      // If the device cannot provide AEC, keep the microphone off during TTS.
    }
  }

  Future<void> _stopBargeInMonitor() async {
    await bargeInAmplitudeSubscription?.cancel();
    bargeInAmplitudeSubscription = null;
    await bargeInPcmSubscription?.cancel();
    bargeInPcmSubscription = null;
    try {
      if (await bargeInRecorder.isRecording()) await bargeInRecorder.stop();
    } catch (_) {}
  }

  Future<void> _handleBargeIn() async {
    await tts.stop();
    await _stopBargeInMonitor();
    if (!voiceConversationMode || !mounted) return;
    await _listenForBargeIn();
  }

  Future<void> _disposeBargeInRecorder() async {
    await _stopBargeInMonitor();
    await bargeInRecorder.dispose();
  }

  Future<void> _speakMessage(int i) async {
    if (i < 0 || i >= messages.length) return;
    final text = messages[i].text.trim();
    if (text.isEmpty) return;
    try {
      await tts.stop();
      await tts.setVolume(1.0);
      final voiceStyle = Supabase.instance.client.auth.currentUser?.userMetadata?['assistant_voice'] as String? ?? 'MJKAI Natural';
      final speechRate = switch (voiceStyle) {
        'Calm' => 0.40,
        'Energetic' => 0.52,
        _ => 0.46,
      };
      final speechPitch = switch (voiceStyle) {
        'Calm' => 0.92,
        'Energetic' => 1.08,
        _ => 1.0,
      };
      await tts.setSpeechRate(speechRate);
      await tts.setPitch(speechPitch);
      final locale = _voiceLocaleFor(text);
      var activeLocale = locale;
      try {
        await tts.setLanguage(activeLocale);
      } catch (_) {
        activeLocale = 'en-US';
        await tts.setLanguage(activeLocale);
      }
      // Prefer a matching installed system voice; the OS supplies the actual voice quality.
      try {
        final dynamic availableVoices = await tts.getVoices;
        if (availableVoices is List) {
          final matching = availableVoices.where((voice) =>
              voice is Map &&
              (voice['locale']?.toString().toLowerCase() ?? '')
                  .startsWith(activeLocale.substring(0, 2).toLowerCase())).toList();
          if (matching.isNotEmpty) {
            matching.sort((a, b) {
              final aQuality = (a['quality'] is num) ? (a['quality'] as num).toInt() : 0;
              final bQuality = (b['quality'] is num) ? (b['quality'] as num).toInt() : 0;
              return bQuality.compareTo(aQuality);
            });
            final selected = matching.first;
            await tts.setVoice({
              'name': selected['name'].toString(),
              'locale': selected['locale'].toString(),
            });
          }
        }
      } catch (_) {
        // The platform may not expose a voice catalogue; use its default voice.
      }
      // Keep speech recognition stopped during TTS. A separate recorder uses
      // Android voice-communication AEC/noise suppression only for interruption detection.
      await speech.stop();
      await tts.awaitSpeakCompletion(true);
      if (voiceConversationMode) await _startBargeInMonitor();
      await tts.speak(text);
      await _stopBargeInMonitor();
      if (voiceConversationMode && mounted && !_bargeInTriggered) {
        await _listenForBargeIn();
      }
    } catch (e) {
      if (mounted) snack('Voice playback unavailable: $e');
    }
  }

  Future<void> _regenerateMessage(int i) async {
    final userIndex = i > 0 ? messages.lastIndexWhere((m) => m.user, i - 1) : -1;
    if (userIndex < 0) return;
    final old = messages[i];
    setState(() => old.text = 'Thinking…');
    try {
      final reply = await MjkAiBackend.instance.sendChatMessage(messages[userIndex].text);
      if (mounted) setState(() => old.text = reply);
    } catch (e) {
      if (mounted) setState(() => old.text = 'Regenerate failed: $e');
    }
  }

  void editMessage(int i) {
    setState(() { editing = true; editingIndex = i; composer.text = messages[i].text; });
    focus.requestFocus();
  }

  void messageMenu(int i) {
    final user = messages[i].user;
    showModalBottomSheet<void>(context: context, backgroundColor: const Color(0xFF211B30),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (ctx) => SafeArea(child: Padding(padding: const EdgeInsets.all(18), child: Wrap(spacing: 8, runSpacing: 8, children: user
        ? [
          actionChip(Icons.edit_outlined, 'Edit', () { Navigator.pop(ctx); editMessage(i); }),
          actionChip(Icons.copy, 'Copy', () { Navigator.pop(ctx); _copyMessage(i); }),
          actionChip(Icons.share, 'Share', () { Navigator.pop(ctx); _shareMessage(i); }),
          actionChip(Icons.more_horiz, 'More', () { Navigator.pop(ctx); moreMessageMenu(i); }),
        ]
        : [
          actionChip(Icons.volume_up, 'Play voice', () { Navigator.pop(ctx); _speakMessage(i); }),
          actionChip(Icons.copy, 'Copy', () { Navigator.pop(ctx); _copyMessage(i); }),
          actionChip(Icons.refresh, 'Regenerate', () { Navigator.pop(ctx); _regenerateMessage(i); }),
          actionChip(Icons.share, 'Share', () { Navigator.pop(ctx); _shareMessage(i); }),
          actionChip(Icons.more_horiz, 'More', () { Navigator.pop(ctx); moreMessageMenu(i); }),
        ]))));
  }

  Widget actionChip(IconData icon, String label, VoidCallback tap) => ActionChip(
    avatar: Icon(icon, size: 18, color: const Color(0xFFD8C7FF)), label: Text(label, style: const TextStyle(color: Colors.white)),
    backgroundColor: const Color(0xFF302742), side: BorderSide.none, onPressed: tap);

  void moreMessageMenu(int i) {
    showModalBottomSheet<void>(context: context, backgroundColor: const Color(0xFF211B30),
      builder: (ctx) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
        ListTile(leading: const Icon(Icons.copy, color: Colors.white70), title: const Text('Copy message', style: TextStyle(color: Colors.white)), onTap: () { Navigator.pop(ctx); _copyMessage(i); }),
        ListTile(leading: const Icon(Icons.extension_outlined, color: Color(0xFFBBA5F2)), title: const Text('Reconnect / manage plugins', style: TextStyle(color: Colors.white)), onTap: () { Navigator.pop(ctx); Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PluginsScreen())); }),
        ListTile(leading: const Icon(Icons.delete_outline, color: Colors.redAccent), title: const Text('Delete message', style: TextStyle(color: Colors.white)), onTap: () { Navigator.pop(ctx); setState(() => messages.removeAt(i)); }),
      ])));
  }

  void chatOptions() {
    final opts = <(IconData, String)>[
      (Icons.search, 'Search in conversation'),
      (Icons.share_outlined, 'Share conversation'),
      (Icons.download_outlined, 'Export conversation'),
      (Icons.extension_outlined, 'Reconnect / manage plugins'),
      (Icons.delete_outline, 'Delete conversation'),
      (Icons.hearing, wakeWordEnabled ? 'Disable wake phrase' : 'Enable wake phrase'),
    ];
    showModalBottomSheet<void>(context: context, backgroundColor: const Color(0xFF17131F),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 38, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(4))),
          const SizedBox(height: 15), const Align(alignment: Alignment.centerLeft, child: Text('Chat options', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17))),
          ...opts.map((o) => ListTile(contentPadding: EdgeInsets.zero, leading: Icon(o.$1, color: o.$2.startsWith('Delete') ? Colors.redAccent : const Color(0xFFBBA5F2)),
            title: Text(o.$2, style: const TextStyle(color: Colors.white)), onTap: () { Navigator.pop(ctx); handleOption(o.$2); })),
        ]))));
  }

  void handleOption(String option) {
    if (option == 'Reconnect / manage plugins') {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PluginsScreen()));
      return;
    }
    if (option == 'Enable wake phrase' || option == 'Disable wake phrase') {
      unawaited(_toggleWakeWord());
      return;
    }
    if (option == 'Share conversation' || option == 'Export conversation') {
      final transcript = messages.map((m) => '${m.user ? 'You' : 'MjkAI'}: ${m.text}').join('\n\n');
      if (transcript.isNotEmpty) Share.share(transcript);
      return;
    }
    if (option == 'Search in conversation') {
      final controller = TextEditingController();
      showDialog<void>(context: context, builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF211B30),
        title: const Text('Search conversation', style: TextStyle(color: Colors.white)),
        content: TextField(controller: controller, autofocus: true, style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(hintText: 'Search messages')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(onPressed: () {
            final query = controller.text.toLowerCase();
            final index = messages.lastIndexWhere((m) => m.text.toLowerCase().contains(query));
            Navigator.pop(ctx);
            if (index >= 0 && scroll.hasClients) scroll.animateTo(
              (index * 150.0).clamp(0.0, scroll.position.maxScrollExtent),
              duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
            else snack('No matching message found');
            controller.dispose();
          }, child: const Text('Find')),
        ],
      ));
      return;
    }
    if (option == 'Delete conversation') {
      showDialog<void>(context: context, builder: (ctx) => AlertDialog(backgroundColor: const Color(0xFF211B30),
        title: const Text('Delete conversation?', style: TextStyle(color: Colors.white)),
        content: const Text('This clears the messages from this chat.', style: TextStyle(color: Colors.white70)),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(onPressed: () { Navigator.pop(ctx); newChat(); }, child: const Text('Delete', style: TextStyle(color: Colors.redAccent)))]));
    }
  }

  void attachments() {
    final items = <(IconData, String, Color)>[
      (Icons.photo_library_outlined, 'Gallery', violet),
      (Icons.camera_alt_outlined, 'Camera', cyan),
    ];
    showModalBottomSheet<void>(context: context, isScrollControlled: true, backgroundColor: const Color(0xFF17131F),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(18, 16, 18, 22), child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(children: [const Icon(Icons.attach_file, color: violet), const SizedBox(width: 10), const Expanded(child: Text('Attach anything', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold))),
          IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close, color: Colors.white70))]),
        const SizedBox(height: 10),
        GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), itemCount: items.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, crossAxisSpacing: 10, mainAxisSpacing: 10, childAspectRatio: 1.05),
          itemBuilder: (context, i) { final item = items[i]; return InkWell(borderRadius: BorderRadius.circular(17),
            onTap: () { Navigator.pop(ctx); if (item.$2 == 'Camera') { Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LiveCameraScreen())); } else { _pickGalleryImage(); } },
            child: Container(decoration: BoxDecoration(color: const Color(0xFF211D2C), borderRadius: BorderRadius.circular(17), border: Border.all(color: const Color(0xFF343047))),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(item.$1, color: item.$3, size: 30), const SizedBox(height: 9),
                Text(item.$2, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600))]))); }),
        const SizedBox(height: 10),

      ]))));
  }

  void showQuickActions() {
    showModalBottomSheet<void>(context: context, backgroundColor: const Color(0xFF090B0F),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (sheet) => SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(width: 38, height: 4, decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(4))),
          const SizedBox(height: 16),
          const Align(alignment: Alignment.centerLeft, child: Text('Quick actions', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17))),
          const SizedBox(height: 12),
          Row(children: [
            _quickActionTile(Icons.queue_rounded, 'Queue Job', () { Navigator.pop(sheet); focus.requestFocus(); }),
            const SizedBox(width: 9),
            _quickActionTile(Icons.attach_file_rounded, 'Attach Spec', () { Navigator.pop(sheet); _pickSpecFile(); }),
            const SizedBox(width: 9),
            _quickActionTile(Icons.key_rounded, 'Request Secret', () { Navigator.pop(sheet); _requestSecret(); }),
          ]),
          const SizedBox(height: 9),
          Row(children: [
            _quickActionTile(Icons.extension_outlined, 'Plugins', () {
              Navigator.pop(sheet);
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PluginsScreen()));
            }),
            const SizedBox(width: 9),
            const Expanded(child: SizedBox.shrink()),
            const SizedBox(width: 9),
            const Expanded(child: SizedBox.shrink()),
          ]),
        ]))));
  }

  Widget _quickActionTile(IconData icon, String label, VoidCallback onTap) => Expanded(
    child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(14),
      child: Container(padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 6),
        decoration: BoxDecoration(color: const Color(0xFF15121D), borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF5A4722))),
        child: Column(children: [
          Icon(icon, color: cyan, size: 25), const SizedBox(height: 8),
          Text(label, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600)),
        ]))),
  );

  Future<void> _pickSpecFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom, allowedExtensions: ['md', 'txt', 'json', 'yaml', 'yml'], withData: true);
      if (result == null || result.files.isEmpty) return;
      final file = result.files.single;
      final bytes = file.bytes;
      if (bytes == null) { snack('Could not read the selected specification file.'); return; }
      final content = utf8.decode(bytes, allowMalformed: true);
      if (content.length > 30000) { snack('Spec file is too large. Keep it under 30,000 characters.'); return; }
      setState(() {
        final prefix = 'Specification: ${file.name}\n\n';
        composer.text = composer.text.trim().isEmpty ? '$prefix$content' : '${composer.text.trim()}\n\n$prefix$content';
      });
      focus.requestFocus();
    } catch (e) {
      if (mounted) snack('Could not attach spec: $e');
    }
  }

  Future<void> _requestSecret() async {
    if (historyJobs.isEmpty) { snack('Pehle ek job queue karein, phir us job ke liye secret request kar sakte hain.'); return; }
    final name = TextEditingController();
    final reason = TextEditingController();
    final jobId = historyJobs.first['id'] as String?;
    if (jobId == null) { snack('No eligible job was found.'); return; }
    await showDialog<void>(context: context, builder: (dialog) => AlertDialog(
      backgroundColor: const Color(0xFF17131F),
      title: const Text('Request a secret', style: TextStyle(color: Colors.white)),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: name, style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(labelText: 'Secret name', hintText: 'e.g. API_KEY')),
        TextField(controller: reason, maxLines: 3, style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(labelText: 'Why is it needed?')),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialog), child: const Text('Cancel')),
        FilledButton(onPressed: () async {
          final secretName = name.text.trim();
          if (secretName.isEmpty) return;
          try {
            await Supabase.instance.client.from('secrets_requests').insert({
              'job_id': jobId, 'secret_name': secretName,
              'description': reason.text.trim(), 'status': 'pending',
            });
            if (dialog.mounted) Navigator.pop(dialog);
            if (mounted) snack('Secret request submitted for approval. Never paste the secret value into chat.');
          } catch (e) {
            if (mounted) snack('Secret request failed: $e');
          }
        }, child: const Text('Submit request')),
      ],
    ));
    name.dispose(); reason.dispose();
  }

  Future<void> _pickGalleryImage() async {
    try {
      final image = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 88);
      if (image == null || !mounted) return;
      final bytes = await image.readAsBytes();
      if (!mounted) return;
      showDialog<void>(context: context, builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF17131F),
        title: const Text('Selected image', style: TextStyle(color: Colors.white)),
        content: SizedBox(width: 260, height: 260, child: ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.memory(bytes, fit: BoxFit.contain))),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close'))],
      ));
    } catch (error) {
      if (mounted) snack('Gallery open nahi hui: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasText = composer.text.trim().isNotEmpty;
    final screenWidth = MediaQuery.of(context).size.width;
    final drawerWidth = (screenWidth * .82).clamp(280.0, 340.0).toDouble();
    return Stack(clipBehavior: Clip.hardEdge, children: [
      Scaffold(backgroundColor: bg, appBar: AppBar(toolbarHeight: 76, titleSpacing: 4, automaticallyImplyLeading: false,
        backgroundColor: bg, elevation: 0, surfaceTintColor: Colors.transparent, title: const SizedBox.shrink(),
        leading: IconButton(tooltip: 'Open drawer', onPressed: () => setState(() => drawerOpen = true),
          icon: Container(width: 40, height: 40, decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF15120B), border: Border.all(color: const Color(0xFFB8841E))),
            child: const Icon(Icons.menu_rounded, color: Colors.white, size: 21))),
        actions: [
          IconButton(tooltip: 'Chat options', onPressed: chatOptions, icon: Container(width: 40, height: 40,
            decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF15120B), border: Border.all(color: const Color(0xFF5A4722))),
            child: const Icon(Icons.more_horiz, color: Colors.white))),
          IconButton(tooltip: 'New chat', onPressed: newChat, icon: Container(width: 40, height: 40,
            decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF211A0B), border: Border.all(color: const Color(0xFFF5C85C))),
            child: const Icon(Icons.add_rounded, color: Colors.white, size: 27))),
          const SizedBox(width: 8),
        ]),
        body: SafeArea(child: Column(children: [
          Expanded(child: messages.isEmpty ? const SizedBox.expand() : ListView.builder(controller: scroll,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20), itemCount: messages.length,
            itemBuilder: (context, i) => messageBubble(i, messages[i]))),
          if (editing) Container(margin: const EdgeInsets.fromLTRB(16, 4, 16, 0), padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(color: const Color(0xFF211B30), borderRadius: BorderRadius.circular(12)),
            child: Row(children: [const Icon(Icons.edit, size: 15, color: violet), const SizedBox(width: 8),
              const Expanded(child: Text('Editing message', style: TextStyle(color: Colors.white70, fontSize: 12))),
              TextButton(onPressed: () { setState(() { editing = false; editingIndex = null; composer.clear(); }); focus.unfocus(); }, child: const Text('Cancel'))])),
          composerBox(hasText),
        ]))),
      if (drawerOpen) ...[
        Positioned.fill(child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => drawerOpen = false),
          child: Container(color: Colors.black.withValues(alpha: .28)))),
        AnimatedPositioned(
          duration: const Duration(milliseconds: 260), curve: Curves.easeOutCubic,
          left: 0, top: 0, bottom: 0, width: drawerWidth,
          child: GestureDetector(
            onHorizontalDragUpdate: (d) { if (d.delta.dx < -5) setState(() => drawerOpen = false); },
            child: _buildLeftDrawer(),
          )),
      ] else
        Positioned(left: 0, top: 0, bottom: 0, width: 36,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onHorizontalDragUpdate: (d) { if (d.delta.dx > 7) setState(() => drawerOpen = true); },
            child: const SizedBox.expand())),
    ]);
  }

  Widget _buildLeftDrawer() {
    return Material(
      color: const Color(0xFF07070D),
      elevation: 18,
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.centerLeft, end: Alignment.centerRight,
            colors: [Color(0xFF160D27), Color(0xFF090911), Color(0xFF07070D)], stops: [0, .16, 1]),
          border: const Border(right: BorderSide(color: Color(0xFF302044), width: .8)),
          boxShadow: [BoxShadow(color: violet.withValues(alpha: .28), blurRadius: 24, spreadRadius: 2, offset: const Offset(5, 0))],
        ),
        child: SafeArea(child: Column(children: [
          Padding(padding: const EdgeInsets.fromLTRB(14, 10, 12, 12), child: Row(children: [
            const MjkAiLogo(size: 39, borderRadius: 12),
            const SizedBox(width: 10),
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('MJ KAI', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.1, fontSize: 16)),
              Text('Your Personal AI', style: TextStyle(color: muted, fontSize: 10)),
            ])),
            IconButton(tooltip: 'Live Camera Preview', onPressed: () { setState(() => drawerOpen = false); Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LiveCameraScreen())); },
              icon: const Icon(Icons.camera_alt_outlined, color: cyan, size: 21)),
            IconButton(tooltip: 'Close drawer', onPressed: () => setState(() => drawerOpen = false),
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 21)),
          ])),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 14), child: TextField(
            controller: historySearch, focusNode: historySearchFocus,
            onChanged: (_) => setState(() {}),
            style: const TextStyle(color: Colors.white, fontSize: 13),
            decoration: InputDecoration(
              hintText: 'Search chats and app features...', hintStyle: const TextStyle(color: muted, fontSize: 12),
              prefixIcon: const Icon(Icons.search, color: cyan, size: 20), isDense: true,
              filled: true, fillColor: const Color(0xFF101827),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: const BorderSide(color: Color(0xFF263A55))),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: const BorderSide(color: cyan)),
            ))),
          Expanded(child: ListView(padding: EdgeInsets.zero, children: [
            _drawerGrid('FEATURES', const [
              (Icons.view_in_ar_outlined, 'Models'), (Icons.psychology_outlined, 'Memory'),
              (Icons.smart_toy_outlined, 'Local AI'), (Icons.cloud_outlined, 'Cloud AI'),
              (Icons.task_alt_rounded, 'Tasks & Automation'), (Icons.folder_copy_outlined, 'Projects'),
              (Icons.extension_outlined, 'Plugins'), (Icons.settings_outlined, 'Settings'),
            ]),
            _drawerGrid('CHAT CONTROLS', const [
              (Icons.add_task_rounded, 'New Chat'), (Icons.refresh_rounded, 'Refresh History'),
              (Icons.delete_sweep_outlined, 'Clear Chat'), (Icons.lock_outline, 'Lock'),
            ]),
            const Padding(padding: EdgeInsets.symmetric(horizontal: 14, vertical: 7), child: Divider(color: Color(0xFF292238), height: 1)),
            Padding(padding: const EdgeInsets.fromLTRB(16, 5, 12, 5), child: Row(children: [
              const Expanded(child: Text('CHAT HISTORY', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: .7))),
              IconButton(tooltip: 'Search history', visualDensity: VisualDensity.compact,
                onPressed: () => historySearchFocus.requestFocus(), icon: const Icon(Icons.search, color: muted, size: 19)),
            ])),
            for (final job in historyJobs.where((job) =>
              (job['prompt'] as String? ?? '').toLowerCase().contains(historySearch.text.toLowerCase())))
              ListTile(
                dense: true, contentPadding: const EdgeInsets.only(left: 15, right: 8),
                leading: const Icon(Icons.chat_bubble_outline, color: muted, size: 18),
                title: Text(job['prompt'] as String? ?? 'MjkAI task', maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Color(0xFFE5E0EF), fontSize: 12)),
                subtitle: Text(job['status'] as String? ?? '', style: const TextStyle(color: muted, fontSize: 10)),
                trailing: PopupMenuButton<String>(
                  color: const Color(0xFF211B30), icon: const Icon(Icons.more_vert, color: cyan, size: 19),
                  onSelected: (value) => _historyMenuAction(job, value),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'open', child: Text('Open task')),
                    PopupMenuItem(value: 'copy', child: Text('Copy prompt')),
                    PopupMenuItem(value: 'share', child: Text('Share task')),
                    PopupMenuItem(value: 'delete', child: Text('Delete history')),
                  ],
                ),
                onTap: () => _openHistoryJob(job),
              ),
            if (historyJobs.isEmpty)
              const Padding(padding: EdgeInsets.all(16), child: Text('No task history yet.', style: TextStyle(color: muted, fontSize: 12))),
            TextButton(onPressed: _loadHistory,
              child: const Text('Refresh history', style: TextStyle(color: cyan, fontSize: 12))),
          ])),
          const Divider(color: Color(0xFF292238), height: 1),
          Padding(padding: const EdgeInsets.fromLTRB(8, 10, 8, 12), child: Row(children: [
            _drawerNav(Icons.person_outline, 'Profile', onTap: () {
              setState(() => drawerOpen = false);
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProfileScreen()));
            }),
            _drawerNav(Icons.add, 'New Chat', onTap: () { setState(() => drawerOpen = false); newChat(); }),
            _drawerNav(Icons.extension_outlined, 'Plugins', onTap: () {
              setState(() => drawerOpen = false);
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PluginsScreen()));
            }),
            _drawerNav(Icons.settings_outlined, 'Settings', onTap: () {
              setState(() => drawerOpen = false);
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
            }),
          ])),
        ])),
      ),
    );
  }

  Widget _drawerGrid(String title, List<(IconData, String)> items) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 12, 12, 2),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(padding: const EdgeInsets.only(left: 8, bottom: 5),
        child: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: .8))),
      ...items.map((item) => ListTile(
        dense: true, visualDensity: const VisualDensity(vertical: -2),
        contentPadding: const EdgeInsets.symmetric(horizontal: 8),
        leading: Icon(item.$1, color: cyan, size: 20),
        title: Text(item.$2, style: const TextStyle(color: Color(0xFFE8E3F1), fontSize: 13, fontWeight: FontWeight.w500)),
        trailing: const Icon(Icons.chevron_right, color: muted, size: 18),
        onTap: () => _handleDrawerAction(item.$2),
      )),
    ]),
  );

  void _handleDrawerAction(String action) {
    setState(() => drawerOpen = false);
    switch (action) {
      case 'Models':
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AiModelsScreen()));
        break;
      case 'Memory':
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MemoryScreen()));
        break;
      case 'Local AI':
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LocalAiScreen()));
        break;
      case 'Cloud AI':
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CloudAiScreen()));
        break;
      case 'Tasks & Automation':
      case 'History':
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const TasksAutomationScreen()));
        break;
      case 'Projects':
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProjectsScreen()));
        break;
      case 'Plugins':
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PluginsScreen()));
        break;
      case 'Settings':
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
        break;
      case 'New Chat':
        newChat();
        focus.requestFocus();
        break;
      case 'Refresh History':
        _loadHistory();
        break;
      case 'Clear Chat':
        newChat();
        break;
      case 'Lock':
        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const PinLockScreen()));
        break;
    }
  }

  Widget _drawerFeature(IconData icon, String label) => InkWell(
    onTap: () {
      setState(() => drawerOpen = false);
      if (label == 'AI Models') {
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AiModelsScreen()));
      } else if (label == 'Memory') {
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MemoryScreen()));
      } else if (label == 'Local AI') {
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LocalAiScreen()));
      } else if (label == 'Cloud AI') {
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CloudAiScreen()));
      } else if (label == 'Tasks & Automation') {
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const TasksAutomationScreen()));
      } else if (label == 'Projects') {
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProjectsScreen()));
      } else {
        snack('$label — feature screen coming next');
      }
    },
    child: Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9), child: Row(children: [
      Icon(icon, color: cyan, size: 21), const SizedBox(width: 13),
      Text(label, style: const TextStyle(color: Color(0xFFE8E3F1), fontSize: 13, fontWeight: FontWeight.w500)),
      const Spacer(), const Icon(Icons.chevron_right, color: muted, size: 18),
    ])));

  Widget _drawerNav(IconData icon, String label, {VoidCallback? onTap}) => Expanded(
    child: InkWell(onTap: onTap ?? () { setState(() => drawerOpen = false); snack('$label screen coming next'); },
      borderRadius: BorderRadius.circular(11),
      child: Padding(padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 1), child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: cyan, size: 20), const SizedBox(height: 4),
        Text(label, maxLines: 1, style: const TextStyle(color: Color(0xFFD9D3E5), fontSize: 9)),
      ]))));

  Widget messageBubble(int i, _ChatMessage m) {
    if (m.user) return Align(alignment: Alignment.centerRight, child: GestureDetector(onLongPress: () => messageMenu(i),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * .82),
        child: IntrinsicWidth(child: Container(margin: const EdgeInsets.only(bottom: 16), padding: const EdgeInsets.fromLTRB(15, 10, 15, 7),
          decoration: BoxDecoration(color: const Color(0xFF101725), borderRadius: BorderRadius.circular(21), border: Border.all(color: const Color(0xFF202B42))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
            Align(alignment: Alignment.centerLeft, child: Text(m.text, style: const TextStyle(color: Colors.white, fontSize: 15, height: 1.45))),
            const SizedBox(height: 4), Text(time(m.time), style: const TextStyle(color: muted, fontSize: 10)),
          ]))))));
    return Padding(padding: const EdgeInsets.only(bottom: 20), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(width: 34, height: 34, margin: const EdgeInsets.only(right: 9, top: 2),
        decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF21143A), border: Border.all(color: const Color(0xFF6442A5))),
        child: const MjkAiLogo(size: 34, borderRadius: 17)),
      Expanded(child: GestureDetector(onLongPress: () => messageMenu(i), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(width: double.infinity, padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: const Color(0xFF11111B), borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFF242238))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(m.text, style: const TextStyle(color: Color(0xFFF4F0FF), fontSize: 15, height: 1.5)),
            if (m.pluginRequest != null) ...[
              const SizedBox(height: 13),
              Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(
                color: const Color(0xFF0B172A), borderRadius: BorderRadius.circular(15),
                border: Border.all(color: const Color(0xFF28466B))),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const CircleAvatar(radius: 19, backgroundColor: Color(0xFF26344B),
                      child: Icon(Icons.code_rounded, color: Colors.white, size: 22)),
                    const SizedBox(width: 10),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Connect ${m.pluginRequest}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      const Text('Review requested access', style: TextStyle(color: muted, fontSize: 11)),
                    ])),
                  ]),
                  const SizedBox(height: 11),
                  const Text('• Account access after authorization\\n• Use approved data for your requests\\n• Sensitive actions require your approval',
                    style: TextStyle(color: Color(0xFFC7C3D2), fontSize: 11, height: 1.5)),
                  const SizedBox(height: 12),
                  SizedBox(width: double.infinity, child: FilledButton.icon(
                    onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PluginsScreen())),
                    icon: const Icon(Icons.add), label: const Text('Connect'),
                    style: FilledButton.styleFrom(backgroundColor: const Color(0xFF175BD8), foregroundColor: Colors.white))),
                  const Text('Authorization screen will open after provider integration is added.',
                    style: TextStyle(color: muted, fontSize: 10)),
                ])),
            ],
          ])),
        const SizedBox(height: 9),
        Wrap(spacing: 18, children: [
          inlineAction(Icons.volume_up_outlined, () => _speakMessage(i)),
          inlineAction(Icons.copy_rounded, () => _copyMessage(i)),
          inlineAction(Icons.refresh_rounded, () => _regenerateMessage(i)),
          inlineAction(Icons.share_outlined, () => _shareMessage(i)),
          inlineAction(Icons.more_horiz, () => messageMenu(i)),
        ]),
        const SizedBox(height: 3), Text(time(m.time), style: const TextStyle(color: muted, fontSize: 10)),
      ]))),
    ]));
  }

  Widget inlineAction(IconData icon, VoidCallback tap) => InkWell(onTap: tap, borderRadius: BorderRadius.circular(8),
    child: Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Icon(icon, color: const Color(0xFFAAA3BB), size: 19)));

  Widget composerBox(bool hasText) => Padding(padding: const EdgeInsets.fromLTRB(14, 9, 14, 12),
    child: AnimatedBuilder(animation: glow, builder: (context, child) {
      final t = glow.value;
      return Container(padding: const EdgeInsets.all(1.5),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(28),
          gradient: LinearGradient(begin: Alignment(-1 + 2 * t, -1), end: Alignment(1 - 2 * t, 1),
            colors: listening ? [violet, cyan, pink, violet] : [const Color(0xFF302448), const Color(0xFF1A263A), const Color(0xFF302044)],
            stops: listening ? [0, .34, .7, 1] : null),
          boxShadow: listening ? [BoxShadow(color: violet.withValues(alpha: .32), blurRadius: 25), BoxShadow(color: cyan.withValues(alpha: .2), blurRadius: 32), BoxShadow(color: pink.withValues(alpha: .2), blurRadius: 35)] : []),
        child: Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
          decoration: BoxDecoration(color: const Color(0xFF090910), borderRadius: BorderRadius.circular(27)),
          child: Row(children: [
            IconButton(tooltip: 'Attach', onPressed: voiceConversationMode ? null : showQuickActions, icon: const Icon(Icons.add_rounded, color: Color(0xFFE3DDF2), size: 27)),
            Expanded(child: voiceConversationMode
              ? Padding(padding: const EdgeInsets.symmetric(vertical: 11), child: Text(
                  listening ? 'Aap boliye, main sun raha hoon...' : 'MjkAI jawab de raha hai...',
                  style: const TextStyle(color: Color(0xFFECE7F8), fontSize: 14)))
              : TextField(controller: composer, focusNode: focus, minLines: 1, maxLines: 5,
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                  decoration: const InputDecoration(hintText: 'Message...', hintStyle: TextStyle(color: Color(0xFF9A95A7)),
                    border: InputBorder.none, isDense: true, contentPadding: EdgeInsets.symmetric(vertical: 11)),
                  onSubmitted: (_) { if (hasText) send(); })),
            Container(width: 46, height: 46, decoration: BoxDecoration(shape: BoxShape.circle,
              color: voiceConversationMode ? const Color(0xFFE92742) : hasText ? const Color(0xFF6747D5) : const Color(0xFF171727),
              border: Border.all(color: voiceConversationMode ? const Color(0xFFFF657A) : const Color(0xFF38304F))),
              child: IconButton(tooltip: voiceConversationMode ? 'End voice call' : hasText ? 'Send message' : 'Start voice call',
                onPressed: voiceConversationMode ? () => stopVoice() : hasText ? send : startVoice,
                icon: Icon(voiceConversationMode ? Icons.call_end_rounded : hasText ? Icons.arrow_upward_rounded : Icons.mic_none_rounded, color: Colors.white, size: 23))),
            const SizedBox(width: 2),
          ])),
      );
    }));

  String time(DateTime d) => d.hour.toString().padLeft(2, '0') + ':' + d.minute.toString().padLeft(2, '0');
}
