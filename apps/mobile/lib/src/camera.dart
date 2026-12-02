import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

/// Why there is no photo; shown with an ARB text.
class CameraError implements Exception {
  const CameraError(this.code);

  /// `camera_denied` or `camera_unavailable`.
  final String code;
}

/// Photos come only from the camera, never from the gallery (hard rule 3,
/// A5). There is deliberately no other source here.
abstract class Camera {
  /// A JPEG just taken, or null when the craftsman closed the camera.
  Future<Uint8List?> take();
}

class DeviceCamera implements Camera {
  final _picker = ImagePicker();

  @override
  Future<Uint8List?> take() async {
    try {
      final x = await _picker.pickImage(
          source: ImageSource.camera, maxWidth: 2560, maxHeight: 2560, imageQuality: 80, requestFullMetadata: false);
      return x == null ? null : await x.readAsBytes();
    } on PlatformException catch (e) {
      throw CameraError(e.code == 'camera_access_denied' ? 'camera_denied' : 'camera_unavailable');
    }
  }
}

final cameraProvider = Provider<Camera>((ref) => DeviceCamera());
