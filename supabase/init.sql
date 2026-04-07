-- Supabase 数据库初始化脚本
-- 万歌双摄 (WanGe DualCam)

-- 启用 UUID 扩展
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================
-- 用户资料表
-- ============================================
CREATE TABLE profiles (
  id UUID REFERENCES auth.users(id) PRIMARY KEY,
  email TEXT,
  nickname TEXT,
  avatar_url TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 行级安全策略
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;

-- 用户可以查看自己的资料
CREATE POLICY "Users can view own profile" ON profiles
  FOR SELECT USING (auth.uid() = id);

-- 用户可以更新自己的资料
CREATE POLICY "Users can update own profile" ON profiles
  FOR UPDATE USING (auth.uid() = id);

-- ============================================
-- 作品表（照片/视频）
-- ============================================
CREATE TABLE works (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,

  -- 作品类型
  work_type TEXT NOT NULL CHECK (work_type IN ('photo', 'video')),

  -- 前/后摄像头图片/视频 URL
  front_image_url TEXT,
  back_image_url TEXT,
  front_video_url TEXT,
  back_video_url TEXT,

  -- 合成后的视频 URL（如果有）
  combined_video_url TEXT,

  -- 元数据
  duration INTEGER, -- 视频时长（秒）
  width INTEGER,    -- 分辨率
  height INTEGER,

  -- 设备信息
  device_model TEXT,
  ios_version TEXT,

  -- 状态
  is_public BOOLEAN DEFAULT false,
  is_deleted BOOLEAN DEFAULT false,

  -- 时间戳
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  deleted_at TIMESTAMPTZ
);

-- 索引
CREATE INDEX works_user_id_idx ON works(user_id);
CREATE INDEX works_created_at_idx ON works(created_at DESC);
CREATE INDEX works_user_created_idx ON works(user_id, created_at DESC);
CREATE INDEX works_public_created_idx ON works(is_public, created_at DESC) WHERE is_public = true AND is_deleted = false;

-- 行级安全策略
ALTER TABLE works ENABLE ROW LEVEL SECURITY;

-- 用户可以查看自己的作品
CREATE POLICY "Users can view own works" ON works
  FOR SELECT USING (auth.uid() = user_id);

-- 用户可以创建自己的作品
CREATE POLICY "Users can create own works" ON works
  FOR INSERT WITH CHECK (auth.uid() = user_id);

-- 用户可以更新自己的作品
CREATE POLICY "Users can update own works" ON works
  FOR UPDATE USING (auth.uid() = user_id);

-- 用户可以删除自己的作品（软删除）
CREATE POLICY "Users can delete own works" ON works
  FOR UPDATE USING (auth.uid() = user_id);

-- ============================================
-- 存储桶配置（Supabase Storage）
-- ============================================

-- 创建存储桶（需要在 Supabase 控制台手动创建，或使用以下 API）
-- 存储桶名称：works
-- 用于存储：front_images/, back_images/, front_videos/, back_videos/, combined_videos/

-- 存储策略
CREATE POLICY "Users can upload to own folder" ON storage.objects
  FOR INSERT WITH CHECK (
    bucket_id = 'works' AND
    (storage.foldername(name))[1] = auth.uid()::text
  );

CREATE POLICY "Users can view own files" ON storage.objects
  FOR SELECT USING (
    bucket_id = 'works' AND
    (storage.foldername(name))[1] = auth.uid()::text
  );

CREATE POLICY "Users can delete own files" ON storage.objects
  FOR DELETE USING (
    bucket_id = 'works' AND
    (storage.foldername(name))[1] = auth.uid()::text
  );

-- ============================================
-- 自动触发器
-- ============================================

-- 新用户自动创建资料
CREATE OR REPLACE FUNCTION handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO profiles (id, email, nickname)
  VALUES (NEW.id, NEW.email, split_part(NEW.email, '@', 1));
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION handle_new_user();

-- 自动更新 updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_profiles_updated_at
  BEFORE UPDATE ON profiles
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_works_updated_at
  BEFORE UPDATE ON works
  FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ============================================
-- 统计视图
-- ============================================

-- 用户作品统计
CREATE VIEW user_work_stats AS
SELECT
  user_id,
  COUNT(*) FILTER (WHERE work_type = 'photo') AS photo_count,
  COUNT(*) FILTER (WHERE work_type = 'video') AS video_count,
  COUNT(*) AS total_count,
  MAX(created_at) AS last_work_at
FROM works
WHERE is_deleted = false
GROUP BY user_id;

-- ============================================
-- 初始数据
-- ============================================

-- 插入测试用户（可选，开发环境使用）
-- INSERT INTO auth.users (email, encrypted_password)
-- VALUES ('test@example.com', crypt('password123', gen_salt('bf')));
