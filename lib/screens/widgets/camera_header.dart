import 'package:flutter/material.dart';

class CameraHeader extends StatelessWidget {
  final bool isRecording;
  final ValueNotifier<Duration> recordDuration;

  const CameraHeader({
    super.key,
    required this.isRecording,
    required this.recordDuration,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 24,
      left: 0,
      right: 0,
      child: Column(
        children: [
          const Text(
            "Camera test task",
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          ValueListenableBuilder<Duration>(
            valueListenable: recordDuration,
            builder: (context, duration, _) {
              if (!isRecording) return const SizedBox.shrink();
              final text =
                  "${duration.inMinutes.toString().padLeft(2, '0')}:${(duration.inSeconds % 60).toString().padLeft(2, '0')}";
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    text,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
