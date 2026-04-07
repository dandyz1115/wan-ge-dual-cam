# 万歌双摄 - 安装指南

## 第一步：安装 Flutter SDK

### Windows 安装

1. **下载 Flutter SDK**
   - 访问：https://docs.flutter.dev/get-started/install/windows
   - 或国内镜像：https://flutter.cn/docs/get-started/install/windows
   - 下载 `flutter_windows_*.zip`

2. **解压安装**
   ```
   将 flutter 解压到 C:\src\flutter
   ```

3. **配置环境变量**
   - 右键"此电脑" → "属性" → "高级系统设置" → "环境变量"
   - 在"用户变量"中找到 `Path`
   - 点击"编辑" → "新建"
   - 添加：`C:\src\flutter\bin`
   - 确定保存

4. **验证安装**
   打开新的命令提示符窗口：
   ```bash
   flutter doctor
   ```

### macOS 安装

```bash
# 使用 Homebrew
brew install --cask flutter

# 验证
flutter doctor
```

## 第二步：安装 Xcode（iOS 开发必需）

### macOS
1. App Store 下载 Xcode
2. 打开 Xcode，同意许可协议
3. 命令行设置：
   ```bash
   sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
   sudo xcodebuild -runFirstLaunch
   ```

### Windows
Windows 无法运行 Xcode，需要：
- 使用 macOS 电脑构建 iOS 应用
- 或使用云构建服务（如 Codemagic、Bitrise）

## 第三步：配置项目

1. **进入项目目录**
   ```bash
   cd C:\WanGe\wan_ge_dual_cam
   ```

2. **安装依赖**
   ```bash
   flutter pub get
   ```

3. **配置 Supabase**
   
   编辑 `lib/core/constants/app_constants.dart`:
   
   ```dart
   static const String supabaseUrl = 'https://你的项目.supabase.co';
   static const String supabaseAnonKey = '你的 anon key';
   ```

4. **配置 iOS**
   ```bash
   cd ios
   pod install
   cd ..
   ```

## 第四步：运行应用

### iOS 真机调试
```bash
# 连接 iPhone
flutter devices

# 运行
flutter run
```

### macOS 桌面（测试用）
```bash
flutter run -d macos
```

## 第五步：构建发布

### iOS Release
```bash
flutter build ios --release
```

然后在 Xcode 中：
1. 打开 `ios/Runner.xcworkspace`
2. 选择 `Product` → `Archive`
3. 上传到 App Store Connect

## 故障排查

### flutter doctor 报错
- **Android license status unknown**: 运行 `flutter doctor --android-licenses`
- **Unable to locate Android SDK**: 安装 Android Studio 或配置 ANDROID_HOME

### iOS 构建失败
- 确保 Xcode 已安装并同意许可
- 运行 `sudo xcodebuild -runFirstLaunch`
- 检查 `ios/Podfile` 配置

### 模拟器无法运行
- iOS 模拟器没有摄像头，必须使用真机
- 使用 `flutter devices` 查看可用设备

## 下一步

安装完成后，参考项目根目录的 `README.md` 了解更多开发细节。
