# 万歌双摄 - 后续开发指南

本文档说明项目当前状态和后续开发任务。

---

## 当前状态 ✅

### 已完成的工作

| 模块 | 文件 | 状态 |
|------|------|------|
| **项目结构** | 完整目录结构 | ✅ 完成 |
| **依赖配置** | pubspec.yaml | ✅ 完成 |
| **主题系统** | lib/core/theme/app_theme.dart | ✅ 完成 |
| **路由配置** | lib/main.dart | ✅ 完成 |
| **认证模块** | login/register screens | ✅ 完成 |
| **首页 UI** | lib/features/home/home_screen.dart | ✅ 完成 |
| **相机 UI** | dual_camera_screen.dart | ✅ 完成（占位） |
| **相册 UI** | gallery_screen.dart | ✅ 完成（空状态） |
| **Supabase 服务** | supabase_service.dart | ✅ 完成 |
| **权限服务** | camera_permission_service.dart | ✅ 完成 |
| **iOS 插件框架** | WanGeDualCameraPlugin.swift | ✅ 完成（基础） |
| **数据库 Schema** | supabase/init.sql | ✅ 完成 |
| **文档** | README.md, INSTALL.md | ✅ 完成 |

---

## 待完成任务 🔧

### 高优先级（P0）

#### 1. Flutter SDK 安装

**任务**: 安装 Flutter SDK 并配置环境

```bash
# Windows
# 1. 下载 https://docs.flutter.dev/get-started/install/windows
# 2. 解压到 C:\src\flutter
# 3. 添加 PATH: C:\src\flutter\bin
# 4. 运行 flutter doctor

# 验证
flutter doctor
```

**为什么**: 没有 Flutter SDK 无法运行和构建应用。

---

#### 2. iOS 原生双摄插件完善

**文件**: `ios/WanGeDualCamera/WanGeDualCameraPlugin.swift`

**当前状态**: 基础框架已创建，但拍照和录像功能未实现。

**需要实现**:

```swift
// 1. 拍照功能 - 使用 AVCapturePhotoOutput
private func setupPhotoOutput() throws {
    let photoOutput = AVCapturePhotoOutput()
    // 配置 photoOutput...
}

// 2. 录像功能 - 使用 AVAssetWriter
private func setupVideoRecording() throws {
    // 配置 AVAssetWriter 写入双路视频
}

// 3. 将视频帧渲染到 Flutter Texture
private func setupTextureRegistry() {
    // 使用 FlutterTextureRegistry 共享 CVPixelBuffer
}
```

**参考资源**:
- [AVCaptureMultiCamSession 文档](https://developer.apple.com/documentation/avfoundation/avcapturemulticamsession)
- [Flutter Platform Channels](https://docs.flutter.dev/development/platform-integration/ios/platform-channels)

---

#### 3. Supabase 配置

**任务**: 创建 Supabase 项目并初始化数据库

**步骤**:
1. 访问 https://supabase.com 创建账号
2. 创建新项目
3. 进入 SQL Editor，运行 `supabase/init.sql`
4. 创建 Storage Bucket:
   - 名称：`works`
   - 公开：false
   - 文件大小限制：100MB
5. 获取 URL 和 Anon Key，更新到 `lib/core/constants/app_constants.dart`

---

### 中优先级（P1）

#### 4. 相机功能完善

**文件**: `lib/features/camera/dual_camera_screen.dart`

**任务**:
- [ ] 连接原生插件 MethodChannel
- [ ] 实现拍照预览效果
- [ ] 实现录像计时器
- [ ] 添加拍照/录像回调
- [ ] 保存到相册

**代码示例**:
```dart
Future<void> _takePhoto() async {
  try {
    final result = await _channel.invokeMethod('takePhoto');
    final imagePath = result['path'];
    // 保存到相册
    await GallerySaver.saveImage(imagePath);
  } catch (e) {
    // 错误处理
  }
}
```

---

#### 5. 相册功能完善

**文件**: `lib/features/camera/gallery_screen.dart`

**任务**:
- [ ] 从 Supabase 获取作品列表
- [ ] 实现网格布局
- [ ] 实现图片预览
- [ ] 实现删除功能
- [ ] 实现分享功能

---

#### 6. 横竖屏切换动画

**文件**: `lib/features/camera/dual_camera_screen.dart`

**任务**:
- [ ] 使用 AnimatedSwitcher 实现平滑过渡
- [ ] 保持相机会话不中断
- [ ] 优化布局切换性能

---

### 低优先级（P2）

#### 7. 性能优化

**任务**:
- [ ] 降低预览分辨率减少发热
- [ ] 添加温度监控
- [ ] 优化内存使用
- [ ] 添加电量监控

---

#### 8. UI/UX 改进

**任务**:
- [ ] 添加加载动画
- [ ] 添加手势操作（双击切换、捏合缩放）
- [ ] 添加滤镜功能
- [ ] 添加美颜效果

---

## 开发环境要求

### 必需
- [x] Flutter SDK 3.16+
- [x] Xcode 15+ (iOS 开发)
- [x] iOS 真机（iPhone XS 及以上）
- [x] Supabase 账号

### 可选
- [ ] Android Studio (Android 开发)
- [ ] VS Code + Flutter 插件
- [ ] macOS (iOS 构建必需)

---

## 运行步骤

### 1. 安装 Flutter
参考 `INSTALL.md`

### 2. 安装依赖
```bash
cd wan_ge_dual_cam
flutter pub get
```

### 3. 配置 Supabase
编辑 `lib/core/constants/app_constants.dart`

### 4. 运行 iOS
```bash
flutter run -d <your-iphone>
```

---

## 常见问题

### Q1: 为什么双摄预览是灰色占位？
A: 需要 iOS 原生插件支持。Flutter 官方 camera 插件不支持同时使用两个摄像头。

### Q2: 模拟器能运行吗？
A: 不能。iOS 模拟器没有摄像头硬件，必须使用真机。

### Q3: 我的设备不支持双摄怎么办？
A: iPhone X 及以下不支持。可以在插件中添加降级逻辑，切换到单摄模式。

### Q4: 发热严重正常吗？
A: 双摄同时运行会增加功耗。建议：
- 限制单次使用时长（5 分钟内）
- 降低预览分辨率
- 在较凉爽的环境使用

---

## 联系与支持

- 项目仓库：(待创建)
- 问题反馈：(待创建)
- 邮箱：support@wange.com

---

## 下一步行动

1. **立即**: 安装 Flutter SDK
2. **今天**: 配置 Supabase 项目
3. **本周**: 完成 iOS 原生插件拍照功能
4. **下周**: 完整功能测试和优化
