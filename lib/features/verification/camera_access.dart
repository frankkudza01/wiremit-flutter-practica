import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';

enum CameraGrant { granted, denied, permanent }

abstract interface class CameraAccess {
  Future<CameraGrant> current();

  Future<CameraGrant> request();

  Future<void> openSettings();
}

class PluginCameraAccess implements CameraAccess {
  const PluginCameraAccess();

  @override
  Future<CameraGrant> current() async {
    return _map(await Permission.camera.status);
  }

  @override
  Future<CameraGrant> request() async {
    return _map(await Permission.camera.request());
  }

  @override
  Future<void> openSettings() async {
    await openAppSettings();
  }

  CameraGrant _map(PermissionStatus status) {
    if (status.isGranted || status.isLimited) return CameraGrant.granted;
    if (status.isPermanentlyDenied || status.isRestricted) {
      return CameraGrant.permanent;
    }
    return CameraGrant.denied;
  }
}

Future<CameraController?> openCamera({
  required Future<List<CameraDescription>> Function() list,
  required bool front,
}) async {
  final cameras = await list();
  if (cameras.isEmpty) return null;
  final want = front ? CameraLensDirection.front : CameraLensDirection.back;
  final matches = cameras.where((camera) => camera.lensDirection == want);
  final description = matches.isEmpty ? cameras.first : matches.first;
  final controller = CameraController(
    description,
    ResolutionPreset.medium,
    enableAudio: false,
  );
  await controller.initialize();
  return controller;
}
