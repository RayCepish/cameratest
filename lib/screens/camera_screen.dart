import 'dart:io';
import 'package:camera/camera.dart';
import 'package:cameratest/screens/widgets/camera_controller.dart';
import 'package:cameratest/screens/widgets/camera_header.dart';
import 'package:cameratest/services/camera_service.dart';
import 'package:cameratest/services/permision_service.dart';
import 'package:flutter/material.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  final _cameraService = CameraService();
  XFile? overlayImage;
  DateTime? _recordStart;
  late final ValueNotifier<Duration> _recordDuration = ValueNotifier(
    Duration.zero,
  );
  bool _isTimerRunning = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final granted = await PermissionService.requestCameraPermission();
    if (!granted) return;
    await _cameraService.initCamera();
    if (mounted) setState(() {});
  }

  void _startTimer() {
    _recordStart = DateTime.now();
    _isTimerRunning = true;
    Future.doWhile(() async {
      if (!_isTimerRunning) return false;
      _recordDuration.value = DateTime.now().difference(_recordStart!);
      await Future.delayed(const Duration(seconds: 1));
      return true;
    });
  }

  void _stopTimer() {
    _isTimerRunning = false;
    _recordDuration.value = Duration.zero;
  }

  Future<void> _handleRecordingToggle() async {
    if (_cameraService.isRecording) {
      final file = await _cameraService.stopRecording();
      _stopTimer();

      if (file != null && mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Video saved: ${file.path}')));
      }
    } else {
      await _cameraService.startRecording();
      _startTimer();
    }

    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _cameraService.dispose();
    _recordDuration.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: !_cameraService.isInitialized
          ? Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CameraPreview(_cameraService.controller!),
                  ),

                  if (overlayImage != null)
                    Opacity(
                      opacity: 0.2,
                      child: Image.file(
                        File(overlayImage!.path),
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),

                  CameraHeader(
                    isRecording: _cameraService.isRecording,
                    recordDuration: _recordDuration,
                  ),

                  CameraControls(
                    cameraService: _cameraService,
                    onChangeCamera: () async {
                      await _cameraService.toggleCamera().then((_) {
                        if (mounted) setState(() {});
                      });
                    },
                    onPickOverlay: (picked) =>
                        setState(() => overlayImage = picked),
                    onToggleRecording: _handleRecordingToggle,
                    onShowMessage: (message) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(message)));
                    },
                  ),
                ],
              ),
            ),
    );
  }
}
