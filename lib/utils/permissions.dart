import 'package:permission_handler/permission_handler.dart';

class PermissionUtils {
  static Future<bool> requestStoragePermission() async {
    final status = await Permission.storage.request();
    return status.isGranted;
  }

  static Future<bool> requestPhotosPermission() async {
    // Untuk Android 13+ yang pakai photo permission
    final status = await Permission.photos.request();
    return status.isGranted;
  }

  static Future<void> requestAllPermissions() async {
    await Permission.storage.request();
    await Permission.photos.request();
  }
}
