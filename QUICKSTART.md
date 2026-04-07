# 万歌双摄 - 快速开始指南

## 前提条件

- [x] Flutter SDK 已安装到 `C:\src\flutter`
- [ ] Git 已安装（推荐：https://git-scm.com/download/win）
- [ ] 网络畅通（首次需要下载 Dart SDK 和依赖）

---

## 步骤 1: 验证 Flutter 安装

打开 **PowerShell** 或 **命令提示符**，运行：

```powershell
C:\src\flutter\bin\flutter.bat doctor
```

**期望输出**:
```
Flutter 3.24.5 • channel stable
Tools • Dart 3.5.0

[✓] Windows Version (Installed)
[✓] Connected device (1 available)
[✓] Network resources
```

如果看到 `[!]` 或 `[✗]` 警告，按照提示修复。

---

## 步骤 2: 安装项目依赖

### 方法 A: 使用批处理脚本（推荐）

1. 打开文件资源管理器
2. 导航到 `C:\WanGe\wan_ge_dual_cam`
3. 双击运行 `init.bat`

### 方法 B: 命令行

```powershell
cd C:\WanGe\wan_ge_dual_cam
C:\src\flutter\bin\flutter.bat pub get
```

**期望输出**:
```
Resolving dependencies...
Downloading packages...
+ dio 5.4.0
+ flutter_riverpod 2.4.9
+ go_router 14.0.0
+ supabase_flutter 2.3.0
...
Got dependencies!
```

---

## 步骤 3: 配置 Supabase

### 3.1 创建 Supabase 项目

1. 访问 https://supabase.com
2. 登录/注册账号
3. 点击 **New Project**
4. 填写：
   - **Name**: `wan-ge-dual-cam`
   - **Database Password**: （请妥善保管）
   - **Region**: `Tokyo (ap-northeast-1)` 或 `Singapore (ap-southeast-1)`

### 3.2 获取 API 密钥

1. 进入项目 Dashboard
2. 点击左侧 **Settings** → **API**
3. 复制：
   - **Project URL**
   - **anon/public key**

### 3.3 更新项目配置

编辑 `C:\WanGe\wan_ge_dual_cam\lib\core\constants\app_constants.dart`:

```dart
static const String supabaseUrl = 'https://xxxxx.supabase.co';
static const String supabaseAnonKey = 'eyJhbG...'; // 你的 key
```

### 3.4 初始化数据库

1. 进入 Supabase Dashboard → **SQL Editor**
2. 点击 **New Query**
3. 复制 `supabase/init.sql` 内容并粘贴
4. 点击 **Run** 执行

### 3.5 创建 Storage Bucket

1. 点击左侧 **Storage**
2. 点击 **New Bucket**
3. Name: `works`
4. Public: `false`
5. 点击 **Create bucket**

---

## 步骤 4: 运行应用

### iOS 开发（需要 macOS）

如果你有 macOS 设备：

```powershell
# 查看可用设备
C:\src\flutter\bin\flutter.bat devices

# 运行应用
C:\src\flutter\bin\flutter.bat run
```

### 桌面开发（Windows 测试）

```powershell
# 启用 Windows 桌面支持
C:\src\flutter\bin\flutter.bat config --enable-windows-desktop

# 运行应用
C:\src\flutter\bin\flutter.bat run -d windows
```

### Web 测试（快速预览）

```powershell
# 启用 Web 支持
C:\src\flutter\bin\flutter.bat config --enable-web

# 运行应用
C:\src\flutter\bin\flutter.bat run -d chrome
```

---

## 常见问题

### Q1: flutter doctor 报错 "Unable to find git"

**解决**: 确保 Git 已安装并添加到 PATH：
```powershell
# 检查 Git
git --version

# 如果没有，安装 Git: https://git-scm.com/download/win
```

### Q2: flutter pub get 失败

**可能原因**:
- 网络问题：使用国内镜像
  ```powershell
  $env:PUB_HOSTED_URL="https://pub.flutter-io.cn"
  $env:FLUTTER_STORAGE_BASE_URL="https://storage.flutter-io.cn"
  C:\src\flutter\bin\flutter.bat pub get
  ```
- Git 未在 PATH 中

### Q3: 找不到设备

**iOS**: 需要 macOS + Xcode + 真机连接  
**Android**: 需要 Android Studio + 模拟器/真机  
**Windows**: 启用桌面支持 `flutter config --enable-windows-desktop`

---

## 下一步开发

1. **运行应用** - 测试 UI 和登录流程
2. **实现双摄功能** - 完善 iOS 原生插件
3. **测试真机** - 需要 iPhone XS 及以上
4. **构建发布** - 参考 `NEXT_STEPS.md`

---

## 项目结构

```
wan_ge_dual_cam/
├── lib/
│   ├── main.dart                    # 入口
│   ├── core/                        # 核心模块
│   │   ├── constants/               # 常量
│   │   ├── theme/                   # 主题
│   │   ├── utils/                   # 工具
│   │   └── providers.dart           # Provider
│   ├── features/                    # 功能模块
│   │   ├── auth/                    # 认证
│   │   ├── camera/                  # 相机
│   │   └── home/                    # 首页
│   └── services/                    # 服务
├── ios/
│   └── WanGeDualCamera/             # iOS 插件
├── supabase/init.sql                # 数据库脚本
├── pubspec.yaml                     # 依赖配置
└── init.bat                         # 初始化脚本
```

---

## 联系支持

- 项目文档：`README.md`
- 安装指南：`INSTALL.md`
- 后续步骤：`NEXT_STEPS.md`
- Supabase 配置：`SUPABASE_SETUP.md`
