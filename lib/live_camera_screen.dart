import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

const _bg = Color(0xFF030306);
const _cyan = Color(0xFF00D9FF);
const _violet = Color(0xFF965CFF);

class LiveCameraScreen extends StatefulWidget {
  const LiveCameraScreen({super.key});
  @override
  State<LiveCameraScreen> createState() => _LiveCameraScreenState();
}

class _LiveCameraScreenState extends State<LiveCameraScreen> {
  final ImagePicker _picker = ImagePicker();
  Uint8List? _capturedImage;
  bool _openingCamera = false;
  String? _cameraError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _openCamera());
  }

  Future<void> _openCamera() async {
    if (_openingCamera) return;
    setState(() { _openingCamera = true; _cameraError = null; });
    try {
      final image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 88,
        preferredCameraDevice: CameraDevice.rear,
      );
      if (!mounted) return;
      if (image != null) {
        final bytes = await image.readAsBytes();
        if (!mounted) return;
        setState(() => _capturedImage = bytes);
      }
    } catch (error) {
      if (mounted) setState(() => _cameraError = 'Camera open nahi ho saki: $error');
    } finally {
      if (mounted) setState(() => _openingCamera = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: _bg,
    appBar: AppBar(
      backgroundColor: _bg,
      foregroundColor: Colors.white,
      title: const Text('MjkAI Camera'),
      actions: [
        IconButton(
          tooltip: 'Open camera',
          onPressed: _openingCamera ? null : _openCamera,
          icon: const Icon(Icons.camera_alt_outlined, color: _cyan),
        ),
      ],
    ),
    body: SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_openingCamera) ...[
                const CircularProgressIndicator(color: _cyan),
                const SizedBox(height: 14),
                const Text('Camera opening…', style: TextStyle(color: Colors.white70)),
              ] else if (_capturedImage != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Image.memory(_capturedImage!, fit: BoxFit.contain),
                ),
                const SizedBox(height: 18),
                const Text('Photo captured', style: TextStyle(color: Colors.white, fontSize: 16)),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _openCamera,
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Take another photo'),
                  style: FilledButton.styleFrom(backgroundColor: _violet),
                ),
              ] else ...[
                const Icon(Icons.camera_alt_outlined, color: _cyan, size: 64),
                const SizedBox(height: 14),
                Text(
                  _cameraError ?? 'Tap below to open your device camera.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, height: 1.4),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: _openCamera,
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Open Camera'),
                  style: FilledButton.styleFrom(backgroundColor: _violet),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}
