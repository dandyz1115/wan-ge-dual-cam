import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Supabase 服务封装
class SupabaseService extends ChangeNotifier {
  SupabaseClient? _client;
  User? _currentUser;

  SupabaseClient get client {
    _client ??= Supabase.instance.client;
    return _client!;
  }

  User? get currentUser => _currentUser;

  bool get isLoggedIn => _currentUser != null;

  /// 初始化（已在 main.dart 中调用）
  Future<void> initialize() async {
    _currentUser = client.auth.currentUser;
    notifyListeners();
  }

  /// 注册
  Future<AuthResponse> register({
    required String email,
    required String password,
    String? nickname,
  }) async {
    final response = await client.auth.signUp(
      email: email,
      password: password,
      data: {
        if (nickname != null) 'nickname': nickname,
      },
    );

    if (response.user != null) {
      _currentUser = response.user;
      notifyListeners();
    }

    return response;
  }

  /// 登录
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final response = await client.auth.signInWithPassword(
      email: email,
      password: password,
    );

    if (response.user != null) {
      _currentUser = response.user;
      notifyListeners();
    }

    return response;
  }

  /// 登出
  Future<void> logout() async {
    await client.auth.signOut();
    _currentUser = null;
    notifyListeners();
  }

  /// 获取当前会话
  // AuthSession? get session => client.auth.currentSession;

  /// 刷新用户信息
  Future<void> refreshUser() async {
    await client.auth.updateUser(UserAttributes());
    _currentUser = client.auth.currentUser;
    notifyListeners();
  }
}

// Provider 实例
final authServiceProvider = ChangeNotifierProvider((ref) => SupabaseService());
