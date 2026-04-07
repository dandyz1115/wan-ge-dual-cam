# 万歌双摄 (WanGe DualCam)

一个同时使用 iOS 前置和后置摄像头进行拍摄的 Flutter 应用。

## 功能特性

- ✅ 前后双摄同时预览
- ✅ 竖屏上下排列，横屏左右排列
- ✅ 拍照功能（开发中）
- ✅ 录像功能（开发中）
- ✅ Supabase 账号登录
- ✅ 作品云端同步（开发中）

## 技术栈

- **前端**: Flutter 3.x + Dart
- **状态管理**: Riverpod
- **路由**: GoRouter
- **后端**: Supabase (PostgreSQL)
- **原生插件**: iOS AVFoundation (AVCaptureMultiCamSession)

## 设备要求

- iOS 13.0+
- iPhone XS 及以上（支持双摄同拍）
- Android（未来支持）

## 开发环境配置

### 1. 安装 Flutter SDK

**Windows:**
1. 下载 Flutter SDK: https://docs.flutter.dev/get-started/install/windows
2. 解压到 `C:\src\flutter`
3. 添加 `C:\src\flutter\bin` 到 PATH 环境变量
4. 运行 `flutter doctor` 验证安装

**macOS:**
```bash
brew install --cask flutter
flutter doctor
```

### 2. 安装依赖

```bash
cd wan_ge_dual_cam
flutter pub get
```

### 3. 配置 Supabase

1. 访问 https://supabase.com 创建项目
2. 获取项目 URL 和 Anon Key
3. 编辑 `lib/core/constants/app_constants.dart`:

```dart
static const String supabaseUrl = 'https://your-project.supabase.co';
static const String supabaseAnonKey = 'your-anon-key';
```

### 4. 运行应用

```bash
# iOS
flutter run

# 指定设备
flutter run -d <device-id>
```

## 项目结构

```
wan_ge_dual_cam/
├── lib/
│   ├── main.dart                    # 应用入口
│   ├── core/                        # 核心模块
│   │   ├── constants/               # 常量
│   │   ├── theme/                   # 主题
│   │   └── utils/                   # 工具
│   ├── features/                    # 功能模块
│   │   ├── auth/                    # 认证
│   │   ├── camera/                  # 相机
│   │   └── home/                    # 首页
│   └── services/                    # 服务层
├── ios/
│   ├── Runner/
│   │   └── Info.plist               # iOS 配置
│   └── WanGeDualCamera/             # 原生插件
│       └── WanGeDualCameraPlugin.swift
└── pubspec.yaml
```

## 原生插件开发

### iOS 双摄插件

位于 `ios/WanGeDualCamera/WanGeDualCameraPlugin.swift`

**关键 API:**
- `AVCaptureMultiCamSession` - iOS 13+ 多摄会话
- `AVCaptureDeviceInput` - 摄像头输入
- `AVCaptureVideoDataOutput` - 视频输出

**MethodChannel 方法:**
- `initialize` - 初始化双摄
- `startPreview` - 开始预览
- `stopPreview` - 停止预览
- `takePhoto` - 拍照
- `startRecording` - 开始录像
- `stopRecording` - 停止录像
- `dispose` - 释放资源

## Supabase 数据库 Schema

```sql
-- 用户作品表
CREATE TABLE works (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id),
  front_image_url TEXT,
  back_image_url TEXT,
  video_url TEXT,
  work_type TEXT CHECK (work_type IN ('photo', 'video')),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 索引
CREATE INDEX works_user_id_idx ON works(user_id);
CREATE INDEX works_created_at_idx ON works(created_at DESC);
```

## 待办事项

### 高优先级
- [ ] 完成 iOS 原生双摄插件
- [ ] 实现拍照功能（AVCapturePhotoOutput）
- [ ] 实现录像功能（AVAssetWriter）
- [ ] 作品保存到相册
- [ ] 作品上传 Supabase Storage

### 中优先级
- [ ] 相册页面实现
- [ ] 作品列表和详情
- [ ] 删除作品功能
- [ ] 横竖屏动画优化

### 低优先级
- [ ] 闪光灯控制
- [ ] 美颜滤镜
- [ ] 视频编辑
- [ ] 分享功能

## 常见问题

### Q: 为什么模拟器无法运行相机？
A: iOS 模拟器没有摄像头硬件，必须使用真机调试。

### Q: 双摄功能支持哪些设备？
A: iPhone XS 及以上机型支持前后双摄同拍。旧设备可降级为单摄模式。

### Q: 发热严重怎么办？
A: 双摄会增加功耗，建议：
- 降低预览分辨率
- 限制单次使用时长
- 添加温度监控

## 许可证

MIT License

## 联系方式

- **Email**: 190647625@qq.com
- **GitHub**: https://github.com/dandyz1115/wan-ge-dual-cam
