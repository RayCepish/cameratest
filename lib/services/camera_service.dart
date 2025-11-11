import 'package:camera/camera.dart';

class CameraService {
  CameraController? controller;
  late List<CameraDescription> cameras;
  bool isRecording = false;

  bool get isInitialized => controller?.value.isInitialized ?? false;

  Future<void> initCamera() async {
    cameras = await availableCameras();
    final backCamera = cameras.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.back,
      orElse: () => cameras.first,
    );
    controller = CameraController(
      backCamera,
      ResolutionPreset.high,
      enableAudio: true,
    );
    await controller!.initialize();
  }

  Future<void> toggleCamera() async {
    if (controller == null) return;

    final current = controller!.description;
    final newLens = current.lensDirection == CameraLensDirection.front
        ? cameras.firstWhere(
            (c) => c.lensDirection == CameraLensDirection.back,
            orElse: () => current,
          )
        : cameras.firstWhere(
            (c) => c.lensDirection == CameraLensDirection.front,
            orElse: () => current,
          );

    await controller!.dispose();
    controller = CameraController(
      newLens,
      ResolutionPreset.high,
      enableAudio: true,
    );
    await controller!.initialize();
  }

  Future<XFile> takePicture() async {
    if (!isInitialized) throw Exception("Camera not initialized");
    return await controller!.takePicture();
  }

  Future<void> startRecording() async {
    if (!isInitialized || isRecording) return;
    await controller!.startVideoRecording();
    isRecording = true;
  }

  Future<XFile?> stopRecording() async {
    if (!isInitialized || !isRecording) return null;
    isRecording = false;
    return await controller!.stopVideoRecording();
  }

  void dispose() {
    controller?.dispose();
  }
}
