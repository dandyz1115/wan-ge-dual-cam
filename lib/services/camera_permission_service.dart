import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

/// 相机权限服务
class CameraPermissionService {
  /// 请求相机权限
  static Future<bool> requestCameraPermission() async {
    final status = await Permission.camera.status;

    if (status.isGranted) {
      return true;
    }

    if (status.isDenied) {
      final result = await Permission.camera.request();
      return result.isGranted;
    }

    // 权限被永久拒绝，需要引导用户去设置
    if (status.isPermanentlyDenied) {
      await openAppSettings();
      return false;
    }

    return false;
  }

  /// 请求麦克风权限（录像需要）
  static Future<bool> requestMicrophonePermission() async {
    final status = await Permission.microphone.status;

    if (status.isGranted) {
      return true;
    }

    if (status.isDenied) {
      final result = await Permission.microphone.request();
      return result.isGranted;
    }

    if (status.isPermanentlyDenied) {
      await openAppSettings();
      return false;
    }

    return false;
  }

  /// 请求存储权限（保存照片/视频需要）
  static Future<bool> requestStoragePermission() async {
    final status = await Permission.photos.status;

    if (status.isGranted) {
      return true;
    }

    if (status.isDenied) {
      final result = await Permission.photos.request();
      return result.isGranted;
    }

    return false;
  }

  /// 检查所有必需的权限
  static Future<Map<String, bool>> checkAllPermissions() async {
    return {
      'camera': await Permission.camera.isGranted,
      'microphone': await Permission.microphone.isGranted,
      'photos': await Permission.photos.isGranted,
    };
  }
}
