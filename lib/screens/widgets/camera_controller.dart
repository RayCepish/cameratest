import 'package:cameratest/services/camera_service.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class CameraControls extends StatelessWidget {
  final CameraService cameraService;
  final Future<void> Function() onChangeCamera, onToggleRecording;
  final void Function(XFile) onPickOverlay;
  final void Function(String message)? onShowMessage;

  const CameraControls({
    super.key,
    required this.cameraService,
    required this.onChangeCamera,
    required this.onToggleRecording,
    required this.onPickOverlay,
    required this.onShowMessage,
  });

  Future<void> _pickOverlay() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file != null) onPickOverlay(file);
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 24,
      left: 10,
      right: 10,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),

        child: Stack(
          alignment: Alignment.center,
          children: [
            GestureDetector(
              onTap: onToggleRecording,
              child: Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: cameraService.isRecording ? Colors.white : Colors.red,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 4),
                ),
                child: cameraService.isRecording
                    ? const Center(
                        child: Icon(Icons.stop, color: Colors.red, size: 32),
                      )
                    : null,
              ),
            ),

            Align(
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.cameraswitch,
                      color: Colors.white,
                      size: 32,
                    ),
                    onPressed: onChangeCamera,
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(
                      Icons.add_circle_outline_outlined,
                      color: Colors.white,
                      size: 32,
                    ),
                    onPressed: _pickOverlay,
                  ),
                ],
              ),
            ),

            Align(
              alignment: Alignment.centerRight,
              child: FloatingActionButton(
                backgroundColor: Colors.white,
                mini: true,
                onPressed: () async {
                  final file = await cameraService.takePicture();
                  if (onShowMessage != null) {
                    onShowMessage!("Photo saved: ${file.path}");
                  }
                },
                child: const Icon(Icons.camera_alt, color: Colors.black),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
