/// 应用常量配置
class AppConstants {
  // 应用信息
  static const String appName = '万歌双摄';
  static const String appVersion = '1.0.0';

  // Supabase 配置 (需要替换为你的实际配置)
  static const String supabaseUrl = 'YOUR_SUPABASE_URL';
  static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY';

  // 相机配置
  static const int defaultPreviewWidth = 1920;
  static const int defaultPreviewHeight = 1080;
  static const int maxVideoDurationSeconds = 300; // 5 分钟

  // 存储路径
  static const String photosDir = '/photos';
  static const String videosDir = '/videos';

  // 路由
  static const String routeHome = '/';
  static const String routeLogin = '/login';
  static const String routeRegister = '/register';
  static const String routeCamera = '/camera';
  static const String routeGallery = '/gallery';

  // 存储键
  static const String keyAuthToken = 'auth_token';
  static const String keyUserId = 'user_id';
}
