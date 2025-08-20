import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionHelper {
  PermissionHelper._();
  static final PermissionHelper instance = PermissionHelper._();

  factory PermissionHelper() => instance;

  Future<void> initCameraPermission() async {
    PermissionStatus status = await Permission.camera.status;

    // Jika sudah granted, tidak perlu melakukan apa-apa
    if (status.isGranted) return;

    // Jika status awal adalah denied atau restricted (iOS)
    if (status.isDenied || status.isRestricted) {
      status = await Permission.camera.request();

      // Jika tetap ditolak setelah request, bisa beri feedback ke user di UI
      if (status.isDenied || status.isRestricted) {
        debugPrint('Permission kamera ditolak oleh pengguna.');
        return;
      }
    }

    // Jika permission ditolak permanen (user pilih "Don't ask again")
    if (status.isPermanentlyDenied) {
      debugPrint('Permission kamera ditolak permanen. Membuka pengaturan...');
      await openAppSettings();
    }
  }
}
