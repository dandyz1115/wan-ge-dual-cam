import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// 双摄相机页面
///
/// TODO: 此页面需要 iOS 原生插件支持才能实现真正的前后双摄
/// 当前为占位实现，展示 UI 和基本交互逻辑
class DualCameraScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic>? params;

  const DualCameraScreen({super.key, this.params});

  @override
  ConsumerState<DualCameraScreen> createState() => _DualCameraScreenState();
}

class _DualCameraScreenState extends ConsumerState<DualCameraScreen> {
  bool _isRecording = false;
  bool _isFrontCameraReady = false;
  bool _isBackCameraReady = false;
  bool _isProcessing = false;
  String? _errorMessage;
  bool _isLandscape = false;

  // MethodChannel 用于调用原生双摄插件
  static const MethodChannel _channel = MethodChannel('com.wange/dual_camera');

  @override
  void initState() {
    super.initState();
    _initDualCamera();
  }

  Future<void> _initDualCamera() async {
    // TODO: 初始化原生双摄插件
    // await _channel.invokeMethod('init');

    setState(() {
      _isFrontCameraReady = true;
      _isBackCameraReady = true;
    });
  }

  @override
  void dispose() {
    // TODO: 释放相机资源
    // _channel.invokeMethod('dispose');
    super.dispose();
  }

  /// 拍照
  Future<void> _takePhoto() async {
    if (_isProcessing) return;

    setState(() => _isProcessing = true);

    try {
      // TODO: 调用原生插件拍照
      // final result = await _channel.invokeMethod('takePhoto');

      // 模拟延迟
      await Future.delayed(const Duration(milliseconds: 500));

      // 拍照反馈
      if (mounted) {
        HapticFeedback.lightImpact();
        _showFlashAnimation();
      }

      // 显示成功提示
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('照片已保存'),
            duration: Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('拍照失败：$e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  /// 开始录像
  Future<void> _startRecording() async {
    if (_isProcessing) return;

    setState(() => _isProcessing = true);

    try {
      // TODO: 调用原生插件开始录像
      // await _channel.invokeMethod('startRecording');

      setState(() => _isRecording = true);

      HapticFeedback.mediumImpact();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('录像启动失败：$e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  /// 停止录像
  Future<void> _stopRecording() async {
    if (_isProcessing) return;

    setState(() => _isProcessing = true);

    try {
      // TODO: 调用原生插件停止录像
      // final result = await _channel.invokeMethod('stopRecording');

      setState(() => _isRecording = false);

      HapticFeedback.lightImpact();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('视频已保存'),
            duration: Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('录像停止失败：$e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }

  /// 显示闪光灯动画
  void _showFlashAnimation() {
    final overlay = Overlay.of(context);
    final entry = OverlayEntry(
      builder: (context) => Positioned.fill(
        child: Container(
          color: Colors.white,
        ),
      ),
    );

    overlay.insert(entry);

    Future.delayed(const Duration(milliseconds: 100), () {
      entry.remove();
    });
  }

  /// 返回
  void _goBack() {
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 相机预览区域
          _buildPreviewArea(),

          // 顶部控制栏
          _buildTopBar(),

          // 底部控制栏
          _buildBottomControls(),

          // 录制时间显示
          if (_isRecording) _buildRecordingTimer(),
        ],
      ),
    );
  }

  /// 预览区域
  Widget _buildPreviewArea() {
    return LayoutBuilder(
      builder: (context, constraints) {
        // 检测横竖屏
        _isLandscape = constraints.maxWidth > constraints.maxHeight;

        return Container(
          color: Colors.black,
          child: _isFrontCameraReady && _isBackCameraReady
              ? _buildDualPreview()
              : _buildLoadingIndicator(),
        );
      },
    );
  }

  /// 双摄预览（上下或左右排列）
  Widget _buildDualPreview() {
    return _isLandscape
        ? _buildLandscapePreview()  // 横屏：左右排列
        : _buildPortraitPreview();  // 竖屏：上下排列
  }

  /// 竖屏预览：上下排列
  Widget _buildPortraitPreview() {
    return Column(
      children: [
        // 后置摄像头（上半部分）
        Expanded(
          child: _buildCameraPreview(
            label: '后置',
            isFront: false,
          ),
        ),
        // 分隔线
        Container(
          height: 1,
          color: Colors.white.withOpacity(0.3),
        ),
        // 前置摄像头（下半部分）
        Expanded(
          child: _buildCameraPreview(
            label: '前置',
            isFront: true,
          ),
        ),
      ],
    );
  }

  /// 横屏预览：左右排列
  Widget _buildLandscapePreview() {
    return Row(
      children: [
        // 后置摄像头（左侧）
        Expanded(
          child: _buildCameraPreview(
            label: '后置',
            isFront: false,
          ),
        ),
        // 分隔线
        Container(
          width: 1,
          color: Colors.white.withOpacity(0.3),
        ),
        // 前置摄像头（右侧）
        Expanded(
          child: _buildCameraPreview(
            label: '前置',
            isFront: true,
          ),
        ),
      ],
    );
  }

  /// 单个摄像头预览（占位）
  Widget _buildCameraPreview({
    required String label,
    required bool isFront,
  }) {
    return Stack(
      children: [
        // 占位预览（灰色背景）
        Container(
          color: Colors.grey[900],
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isFront ? Icons.self_improvement : Icons.photo_camera,
                  size: 48,
                  color: Colors.white54,
                ),
                const SizedBox(height: 8),
                Text(
                  '$label 摄像头预览',
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '（需原生插件支持）',
                  style: TextStyle(
                    color: Colors.white38,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
        // 标签
        Positioned(
          top: 12,
          left: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// 加载中指示器
  Widget _buildLoadingIndicator() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: Colors.white),
          SizedBox(height: 16),
          Text(
            '初始化相机中...',
            style: TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  /// 顶部控制栏
  Widget _buildTopBar() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // 返回按钮
            IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              onPressed: _goBack,
            ),

            // 闪光灯切换（TODO）
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.flash_auto,
                color: Colors.white,
                size: 20,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// 底部控制栏
  Widget _buildBottomControls() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 24),
          color: Colors.transparent,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // 相册按钮（TODO）
              IconButton(
                icon: const Icon(Icons.photo_library, color: Colors.white),
                iconSize: 28,
                onPressed: () => context.push('/gallery'),
              ),

              // 快门/录制按钮
              _buildShutterButton(),

              // 切换摄像头（TODO：双摄模式下可能不需要）
              IconButton(
                icon: const Icon(Icons.cameraswitch, color: Colors.white),
                iconSize: 28,
                onPressed: () {
                  // TODO: 切换摄像头布局
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 快门/录制按钮
  Widget _buildShutterButton() {
    final isPhotoMode = widget.params?['mode'] != 'video';

    if (isPhotoMode) {
      // 拍照模式
      return GestureDetector(
        onTap: _isProcessing ? null : _takePhoto,
        child: Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 4),
          ),
          child: Center(
            child: Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      );
    } else {
      // 录像模式
      return GestureDetector(
        onTap: _isProcessing
            ? null
            : (_isRecording ? _stopRecording : _startRecording),
        child: Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 4),
          ),
          child: Center(
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _isRecording ? Colors.white : Colors.red,
                borderRadius: _isRecording
                    ? BorderRadius.circular(8)
                    : BorderRadius.circular(20),
              ),
            ),
          ),
        ),
      );
    }
  }

  /// 录制计时器
  Widget _buildRecordingTimer() {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 60,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.black54,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                '00:00', // TODO: 实现计时器
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
