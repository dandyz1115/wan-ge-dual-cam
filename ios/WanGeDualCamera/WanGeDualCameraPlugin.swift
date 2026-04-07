import Flutter
import UIKit
import AVFoundation

/// 万歌双摄原生插件
/// 使用 AVFoundation 的 AVCaptureMultiCamSession 实现前后摄像头同时预览
@objc class WanGeDualCameraPlugin: NSObject, FlutterPlugin {

    // MARK: - Properties

    private var registrar: FlutterPluginRegistrar
    private var cameraChannel: FlutterMethodChannel?
    private var cameraEventChannel: FlutterEventChannel?
    private var eventSink: FlutterEventSink?

    // 相机会话
    private var captureSession: AVCaptureMultiCamSession?

    // 前置摄像头
    private var frontCameraInput: AVCaptureDeviceInput?
    private var frontCameraOutput: AVCaptureVideoDataOutput?

    // 后置摄像头
    private var backCameraInput: AVCaptureDeviceInput?
    private var backCameraOutput: AVCaptureVideoDataOutput?

    // 预览层
    private var frontPreviewLayer: AVCaptureVideoPreviewLayer?
    private var backPreviewLayer: AVCaptureVideoPreviewLayer?

    // 状态
    private var isRecording = false
    private var videoWriter: AVAssetWriter?
    private var frontVideoOutput: AVCaptureVideoDataOutput?
    private var backVideoOutput: AVCaptureVideoDataOutput?

    // 相机位置枚举
    enum CameraPosition: String {
        case front = "front"
        case back = "back"
    }

    // MARK: - Initialization

    init(registrar: FlutterPluginRegistrar) {
        self.registrar = registrar
        super.init()

        setupChannels()
    }

    private func setupChannels() {
        // 方法通道
        cameraChannel = FlutterMethodChannel(
            name: "com.wange/dual_camera",
            binaryMessenger: registrar.messenger()
        )

        // 事件通道（用于推送相机帧等实时数据）
        cameraEventChannel = FlutterEventChannel(
            name: "com.wange/dual_camera_events",
            binaryMessenger: registrar.messenger()
        )

        cameraChannel?.setMethodCallHandler { [weak self] call, result in
            self?.handleMethodCall(call, result: result)
        }

        cameraEventChannel?.setStreamHandler(self)
    }

    // MARK: - Plugin Registration

    public static func register(with registrar: FlutterPluginRegistrar) {
        let instance = WanGeDualCameraPlugin(registrar: registrar)
    }

    // MARK: - Method Call Handler

    private func handleMethodCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "initialize":
            initializeCamera(result: result)

        case "startPreview":
            startPreview(result: result)

        case "stopPreview":
            stopPreview(result: result)

        case "takePhoto":
            takePhoto(result: result)

        case "startRecording":
            startRecording(result: result)

        case "stopRecording":
            stopRecording(result: result)

        case "switchCameraLayout":
            switchCameraLayout(result: result)

        case "dispose":
            disposeCamera(result: result)

        default:
            result(FlutterMethodNotImplemented)
        }
    }

    // MARK: - Camera Operations

    /// 初始化相机
    private func initializeCamera(result: @escaping FlutterResult) {
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else {
                DispatchQueue.main.async {
                    result(FlutterError(code: "PLUGIN_ERROR", message: "Plugin instance is nil", details: nil))
                }
                return
            }

            do {
                // 创建多摄会话
                self.captureSession = AVCaptureMultiCamSession()
                self.captureSession?.beginConfiguration()
                self.captureSession?.sessionPreset = .hd1920x1080

                // 获取前置和后置摄像头
                try self.setupFrontCamera()
                try self.setupBackCamera()

                self.captureSession?.commitConfiguration()

                DispatchQueue.main.async {
                    result(["success": true, "message": "双摄初始化成功"])
                }
            } catch {
                DispatchQueue.main.async {
                    result(FlutterError(
                        code: "CAMERA_INIT_ERROR",
                        message: "相机初始化失败：\(error.localizedDescription)",
                        details: nil
                    ))
                }
            }
        }
    }

    /// 设置前置摄像头
    private func setupFrontCamera() throws {
        guard let captureSession = captureSession else { return }

        // 查找前置摄像头
        guard let frontCamera = AVCaptureDevice.default(
            .builtInWideAngleCamera,
            for: .video,
            position: .front
        ) else {
            throw NSError(domain: "CameraError", code: 1, userInfo: [NSLocalizedDescriptionKey: "无法找到前置摄像头"])
        }

        // 创建输入
        frontCameraInput = try AVCaptureDeviceInput(device: frontCamera)

        if captureSession.canAddInput(frontCameraInput!) {
            captureSession.addInput(frontCameraInput!)
        }

        // 创建视频输出
        frontCameraOutput = AVCaptureVideoDataOutput()
        frontCameraOutput?.alwaysDiscardsLateVideoFrames = true
        frontCameraOutput?.videoSettings = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
        ]

        if captureSession.canAddOutput(frontCameraOutput!) {
            captureSession.addOutput(frontCameraOutput!)
        }
    }

    /// 设置后置摄像头
    private func setupBackCamera() throws {
        guard let captureSession = captureSession else { return }

        // 查找后置摄像头
        guard let backCamera = AVCaptureDevice.default(
            .builtInWideAngleCamera,
            for: .video,
            position: .back
        ) else {
            throw NSError(domain: "CameraError", code: 2, userInfo: [NSLocalizedDescriptionKey: "无法找到后置摄像头"])
        }

        // 创建输入
        backCameraInput = try AVCaptureDeviceInput(device: backCamera)

        if captureSession.canAddInput(backCameraInput!) {
            captureSession.addInput(backCameraInput!)
        }

        // 创建视频输出
        backCameraOutput = AVCaptureVideoDataOutput()
        backCameraOutput?.alwaysDiscardsLateVideoFrames = true
        backCameraOutput?.videoSettings = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA
        ]

        if captureSession.canAddOutput(backCameraOutput!) {
            captureSession.addOutput(backCameraOutput!)
        }
    }

    /// 开始预览
    private func startPreview(result: @escaping FlutterResult) {
        guard let captureSession = captureSession else {
            result(FlutterError(code: "SESSION_ERROR", message: "相机会话未初始化", details: nil))
            return
        }

        if !captureSession.isRunning {
            DispatchQueue.global(qos: .userInitiated).async {
                captureSession.startRunning()

                DispatchQueue.main.async {
                    result(["success": true, "message": "预览已启动"])
                }
            }
        } else {
            result(["success": true, "message": "预览已在运行"])
        }
    }

    /// 停止预览
    private func stopPreview(result: @escaping FlutterResult) {
        guard let captureSession = captureSession,
              captureSession.isRunning else {
            result(["success": true, "message": "预览未运行"])
            return
        }

        DispatchQueue.global(qos: .userInitiated).async {
            captureSession.stopRunning()

            DispatchQueue.main.async {
                result(["success": true, "message": "预览已停止"])
            }
        }
    }

    /// 拍照
    private func takePhoto(result: @escaping FlutterResult) {
        // TODO: 实现拍照功能
        // 需要使用 AVCapturePhotoOutput 替代 AVCaptureVideoDataOutput

        result(FlutterError(
            code: "NOT_IMPLEMENTED",
            message: "拍照功能尚未实现",
            details: nil
        ))
    }

    /// 开始录像
    private func startRecording(result: @escaping FlutterResult) {
        if isRecording {
            result(FlutterError(code: "RECORDING_ERROR", message: "正在录像中", details: nil))
            return
        }

        // TODO: 实现录像功能

        result(FlutterError(
            code: "NOT_IMPLEMENTED",
            message: "录像功能尚未实现",
            details: nil
        ))
    }

    /// 停止录像
    private func stopRecording(result: @escaping FlutterResult) {
        if !isRecording {
            result(FlutterError(code: "RECORDING_ERROR", message: "未在录像", details: nil))
            return
        }

        // TODO: 实现停止录像功能

        result(FlutterError(
            code: "NOT_IMPLEMENTED",
            message: "停止录像功能尚未实现",
            details: nil
        ))
    }

    /// 切换相机布局
    private func switchCameraLayout(result: @escaping FlutterResult) {
        // 布局切换在 Flutter 层实现（上下/左右）
        result(["success": true, "message": "布局切换在 Flutter 层处理"])
    }

    /// 释放相机资源
    private func disposeCamera(result: @escaping FlutterResult) {
        captureSession?.stopRunning()
        captureSession = nil
        frontCameraInput = nil
        backCameraInput = nil
        frontCameraOutput = nil
        backCameraOutput = nil

        result(["success": true, "message": "相机资源已释放"])
    }
}

// MARK: - FlutterStreamHandler

extension WanGeDualCameraPlugin: FlutterStreamHandler {
    public func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        self.eventSink = events
        return nil
    }

    public func onCancel(withArguments arguments: Any?) -> FlutterError? {
        self.eventSink = nil
        return nil
    }
}

// MARK: - AVCaptureVideoDataOutputSampleBufferDelegate

extension WanGeDualCameraPlugin: AVCaptureVideoDataOutputSampleBufferDelegate {
    public func captureOutput(_ output: AVCaptureOutput,
                             didOutput sampleBuffer: CMSampleBuffer,
                             from connection: AVCaptureConnection) {
        // 处理视频帧
        // 通过 eventSink 发送到 Flutter 层
    }
}
