# Supabase 配置指南

## 1. 创建 Supabase 项目

1. 访问 https://supabase.com
2. 点击 "Start your project" 或 "New Project"
3. 填写项目信息：
   - **Name**: wan-ge-dual-cam
   - **Database Password**: 设置一个强密码（请妥善保管）
   - **Region**: 选择离你最近的区域（亚洲推荐 Tokyo 或 Singapore）

## 2. 获取 API 密钥

项目创建后：
1. 进入项目 Dashboard
2. 点击左侧 **Settings** (齿轮图标)
3. 选择 **API**
4. 复制以下两个值：
   - **Project URL**: `https://xxxxx.supabase.co`
   - **anon/public key**: `eyJhbG...`（以 eyJ 开头的长字符串）

## 3. 配置项目

编辑 `lib/core/constants/app_constants.dart`：

```dart
static const String supabaseUrl = 'https://你的项目 ID.supabase.co';
static const String supabaseAnonKey = '你的 anon key';
```

## 4. 初始化数据库

1. 进入 Supabase Dashboard
2. 点击左侧 **SQL Editor**
3. 点击 **New Query**
4. 复制并粘贴 `supabase/init.sql` 的全部内容
5. 点击 **Run** 执行

## 5. 创建 Storage Bucket

1. 点击左侧 **Storage**
2. 点击 **New Bucket**
3. 配置：
   - **Name**: `works`
   - **Public**: false（私有）
   - **File size limit**: 104857600 (100MB)
4. 点击 **Create bucket**

### 配置 Storage 策略

进入 `works` bucket → **Policies** → **New Policy**

添加以下策略：

```sql
-- 允许用户上传到自己的文件夹
CREATE POLICY "Users can upload to own folder"
ON storage.objects FOR INSERT
WITH CHECK (bucket_id = 'works' AND (storage.foldername(name))[1] = auth.uid()::text);

-- 允许用户查看自己的文件
CREATE POLICY "Users can view own files"
ON storage.objects FOR SELECT
USING (bucket_id = 'works' AND (storage.foldername(name))[1] = auth.uid()::text);

-- 允许用户删除自己的文件
CREATE POLICY "Users can delete own files"
ON storage.objects FOR DELETE
USING (bucket_id = 'works' AND (storage.foldername(name))[1] = auth.uid()::text);
```

## 6. 验证配置

配置完成后，运行应用测试登录注册功能：

```bash
flutter run
```

## 7. 费用说明

Supabase 免费计划包含：
- 500MB 数据库
- 1GB 文件存储
- 50,000 月活跃用户
- 2GB 带宽

对于个人项目通常够用。

## 8. 环境变量（可选）

如果使用敏感配置，建议创建 `.env` 文件：

```env
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-anon-key
```

然后在 `lib/core/constants/app_constants.dart` 中读取：

```dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

static String get supabaseUrl => dotenv.env['SUPABASE_URL'] ?? '';
static String get supabaseAnonKey => dotenv.env['SUPABASE_ANON_KEY'] ?? '';
```
