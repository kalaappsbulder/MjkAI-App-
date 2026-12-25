import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';
import 'services/backend_api.dart';
import 'mjkai_logo.dart';

const _bg = Color(0xFF030306);
const _cyan = Color(0xFF00D9FF);
const _blue = Color(0xFF526BFF);
const _violet = Color(0xFF965CFF);

class LiveCameraScreen extends StatefulWidget {
  const LiveCameraScreen({super.key});
  @override
  State<LiveCameraScreen> createState() => _LiveCameraScreenState();
}

class _LiveCameraScreenState extends State<LiveCameraScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;
  bool _muted = false;
  bool _flash = false;
  bool _frontCamera = false;
  bool _showLiveText = false;
  bool _openingCamera = false;
  Uint8List? _capturedImage;
  final ImagePicker _picker = ImagePicker();
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();
  bool _speechReady = false;
  bool _listening = false;
  bool _thinking = false;
  String _lastHeard = '';
  String _lastReply = '';

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1900))..repeat(reverse: true);
    WidgetsBinding.instance.addPostFrameCallback((_) => _openCamera());
  }

  @override
  void dispose() {
    _speech.stop();
    _tts.stop();
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _endCall() async {
    await _speech.stop();
    await _tts.stop();
    if (mounted) Navigator.of(context).maybePop();
  }

  Future<void> _openCamera() async {
    if (_openingCamera) return;
    setState(() => _openingCamera = true);
    try {
      final photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 88,
        preferredCameraDevice: _frontCamera ? CameraDevice.front : CameraDevice.rear,
      );
      if (photo != null) {
        final bytes = await photo.readAsBytes();
        if (mounted) setState(() => _capturedImage = bytes);
      }
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Camera open nahi ho saki: $error')));
    } finally {
      if (mounted) setState(() => _openingCamera = false);
    }
  }

  Future<void> _toggleVoice() async {
    if (_listening) {
      await _speech.stop();
      if (mounted) setState(() => _listening = false);
      return;
    }
    if (_muted || _thinking) return;
    try {
      if (!_speechReady) {
        _speechReady = await _speech.initialize(
          onStatus: (status) {
            if (!mounted) return;
            if (status == 'done' || status == 'notListening') {
              setState(() => _listening = false);
            }
          },
          onError: (error) {
            if (!mounted) return;
            setState(() => _listening = false);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Microphone error: ${error.errorMsg}')));
          },
        );
      }
      if (!_speechReady) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Microphone or speech recognition permission is unavailable.')));
        return;
      }
      setState(() { _listening = true; _lastHeard = ''; _lastReply = ''; });
      await _speech.listen(
        listenFor: const Duration(seconds: 55),
        pauseFor: const Duration(seconds: 3),
        partialResults: true,
        onResult: (result) {
          if (!mounted) return;
          setState(() => _lastHeard = result.recognizedWords);
          if (result.finalResult && _lastHeard.trim().isNotEmpty) {
            _speech.stop();
            setState(() => _listening = false);
            _sendVoiceCommand(_lastHeard.trim());
          }
        },
      );
    } catch (error) {
      if (mounted) {
        setState(() => _listening = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Voice start nahi ho saki: $error')));
      }
    }
  }

  Future<void> _sendVoiceCommand(String prompt) async {
    if (mounted) setState(() => _thinking = true);
    try {
      final reply = await MjkAiBackend.instance.sendChatMessage(prompt);
      if (!mounted) return;
      setState(() { _lastReply = reply; _thinking = false; });
      await _tts.setSpeechRate(0.48);
      await _tts.speak(reply);
    } catch (error) {
      if (mounted) {
        setState(() { _thinking = false; _lastReply = 'MjkAI se rabta nahi ho saka: $error'; });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (_capturedImage != null)
              Positioned.fill(child: Image.memory(_capturedImage!, fit: BoxFit.cover))
            else
              const ColoredBox(color: Colors.black),
            if (_openingCamera)
              const Center(child: CircularProgressIndicator(color: _cyan)),
            Positioned(
              top: 12, left: 16, right: 16,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _topButton(Icons.settings_outlined, 'Settings', () {
                    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LiveCameraSettingsScreen()));
                  }),
                  Row(children: [
                    _topButton(Icons.camera_alt_outlined, 'Open camera', _openCamera),
                    const SizedBox(width: 10),
                    _topButton(Icons.cameraswitch_outlined, 'Switch camera next capture', () => setState(() => _frontCamera = !_frontCamera)),
                    const SizedBox(width: 10),
                    _topButton(_flash ? Icons.flash_on_rounded : Icons.flash_off_rounded, 'Flash setting', () => setState(() => _flash = !_flash)),
                    const SizedBox(width: 10),
                    _topButton(Icons.closed_caption_outlined, 'Live Text', () => setState(() => _showLiveText = !_showLiveText), active: _showLiveText),
                  ]),
                ],
              ),
            ),
            if (_showLiveText)
              Positioned(
                left: 28, right: 28, bottom: 154,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(15, 12, 15, 13),
                  decoration: BoxDecoration(
                    color: const Color(0xE6090B14),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0x66526BFF)),
                    boxShadow: const [BoxShadow(color: Color(0x2200D9FF), blurRadius: 24)],
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    _CaptionLine(text: _lastHeard.isEmpty ? 'Aap boliye, MjkAI sun raha hai.' : 'You: $_lastHeard'),
                    const SizedBox(height: 7),
                    _CaptionLine(text: _thinking ? 'MjkAI is thinking…' : (_lastReply.isEmpty ? 'Jawab yahan dikhai dega.' : 'MjkAI: $_lastReply')),
                  ]),
                ),
              ),
            if (_capturedImage == null)
              Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: const [
                  MjkAiLogo(size: 116, borderRadius: 22),
                  SizedBox(height: 12),
                  Text('VOICE  •  VISION ACTIVE', style: TextStyle(color: Color(0xFFAAAFC7), fontSize: 12, letterSpacing: 2)),
                ]),
              ),
            Positioned(
              left: 12, right: 12, bottom: 28,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _callControl(
                    icon: _muted ? Icons.mic_off_rounded : Icons.mic_none_rounded,
                    label: _muted ? 'Unmute' : 'Mute',
                    color: const Color(0xFF171A29),
                    onTap: () {
                      setState(() => _muted = !_muted);
                      if (_muted && _listening) _speech.stop();
                    },
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: GestureDetector(
                    onTap: _toggleVoice,
                    child: AnimatedBuilder(
                    animation: _pulse,
                    builder: (context, child) {
                      final t = _pulse.value;
                      return Container(
                        height: 66,
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(40),
                          gradient: LinearGradient(
                            begin: Alignment(-1 + t, -1), end: Alignment(1 - t, 1),
                            colors: const [_cyan, _blue, _violet, _cyan],
                          ),
                          boxShadow: [
                            BoxShadow(color: _cyan.withValues(alpha: .13 + .16 * t), blurRadius: 22 + 12 * t, spreadRadius: 1),
                            BoxShadow(color: _violet.withValues(alpha: .12 + .18 * (1 - t)), blurRadius: 27 + 12 * (1 - t), spreadRadius: 1),
                          ],
                        ),
                        child: Container(
                          decoration: BoxDecoration(color: const Color(0xFF080910), borderRadius: BorderRadius.circular(38)),
                          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                            for (int i = 0; i < 11; i++)
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 3),
                                child: Container(
                                  width: 4,
                                  height: 8 + (i == 5 ? 25 : (i == 4 || i == 6 ? 17 : (i == 3 || i == 7 ? 11 : 5))) * (.65 + .35 * t),
                                  decoration: BoxDecoration(
                                    color: i < 4 ? _cyan : i < 8 ? _blue : _violet,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                          ]),
                        ),
                      );
                    },
                  ))),
                  const SizedBox(width: 10),
                  _callControl(icon: Icons.call_end_rounded, label: 'End Call', color: const Color(0xFFE71943), onTap: _endCall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _topButton(IconData icon, String tooltip, VoidCallback onTap, {bool active = false}) =>
      Tooltip(message: tooltip, child: Material(
        color: active ? const Color(0xFF152A3C) : const Color(0xCC171927),
        shape: const CircleBorder(side: BorderSide(color: Color(0x443F4C70))),
        child: InkWell(customBorder: const CircleBorder(), onTap: onTap,
          child: SizedBox(width: 44, height: 44, child: Icon(icon, color: active ? _cyan : Colors.white, size: 22))),
      ));

  Widget _callControl({required IconData icon, required String label, required Color color, required VoidCallback onTap}) =>
      Column(mainAxisSize: MainAxisSize.min, children: [
        Material(color: color, shape: const CircleBorder(side: BorderSide(color: Color(0x554F6C9C))),
          child: InkWell(customBorder: const CircleBorder(), onTap: onTap,
            child: SizedBox(width: 58, height: 58, child: Icon(icon, color: Colors.white, size: 27)))),
        const SizedBox(height: 7),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
      ]);
}

class _CaptionLine extends StatelessWidget {
  const _CaptionLine({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Container(width: 3, height: 17, margin: const EdgeInsets.only(right: 10, top: 2),
      decoration: BoxDecoration(color: _cyan, borderRadius: BorderRadius.circular(4))),
    Expanded(child: Text(text, style: const TextStyle(color: Color(0xFFE8EEFF), fontSize: 13, height: 1.35))),
  ]);
}

class LiveCameraSettingsScreen extends StatefulWidget {
  const LiveCameraSettingsScreen({super.key});
  @override
  State<LiveCameraSettingsScreen> createState() => _LiveCameraSettingsScreenState();
}

class _LiveCameraSettingsScreenState extends State<LiveCameraSettingsScreen> {
  bool captions = false;
  bool mirror = true;
  bool autoFlash = false;
  bool voiceEffects = true;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _bg,
    appBar: AppBar(backgroundColor: _bg, foregroundColor: Colors.white, title: const Text('Camera Settings', style: TextStyle(fontWeight: FontWeight.w700))),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      const Text('LIVE CAMERA', style: TextStyle(color: _cyan, fontSize: 11, letterSpacing: 1.6, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      _settingTile(Icons.closed_caption_outlined, 'Live Text', 'Show spoken words on screen', captions, (v) => setState(() => captions = v)),
      _settingTile(Icons.flip_camera_android_outlined, 'Mirror front camera', 'Mirror the selfie camera preview', mirror, (v) => setState(() => mirror = v)),
      _settingTile(Icons.flash_auto_outlined, 'Automatic flash', 'Allow flash to follow camera conditions', autoFlash, (v) => setState(() => autoFlash = v)),
      const Padding(padding: EdgeInsets.symmetric(vertical: 14), child: Divider(color: Color(0xFF29283A))),
      const Text('VOICE EXPERIENCE', style: TextStyle(color: _cyan, fontSize: 11, letterSpacing: 1.6, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      _settingTile(Icons.graphic_eq_rounded, 'Voice-reactive glow', 'Animate the light bar with voice activity', voiceEffects, (v) => setState(() => voiceEffects = v)),
      const SizedBox(height: 18),
      const Text('Camera access, microphone permissions, live transcription and voice activity detection will be connected during device integration.',
        style: TextStyle(color: Color(0xFF9693A5), fontSize: 12, height: 1.5)),
    ]),
  );

  Widget _settingTile(IconData icon, String title, String subtitle, bool value, ValueChanged<bool> onChanged) =>
      Container(margin: const EdgeInsets.only(bottom: 10), decoration: BoxDecoration(
        color: const Color(0xFF101018), borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFF29283A))),
        child: SwitchListTile(
          value: value, onChanged: onChanged, activeThumbColor: _cyan,
          secondary: Icon(icon, color: _violet),
          title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14)),
          subtitle: Text(subtitle, style: const TextStyle(color: Color(0xFF9B96A8), fontSize: 11)),
        ));
}
