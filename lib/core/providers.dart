import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// 导入其他 Provider
export 'supabase_service.dart';

/// 全局 Provider 观察者器
class AppObserver extends ProviderObserver {
  @override
  void didAddProvider(
    ProviderBase<Object?> provider,
    Object? value,
    ProviderContainer container,
  ) {
    debugLog('Provider ${provider.name} initialized with value: $value');
  }

  @override
  void didUpdateProvider(
    ProviderBase<Object?> provider,
    Object? previousValue,
    Object? newValue,
    ProviderContainer container,
  ) {
    debugLog('Provider ${provider.name} updated from $previousValue to $newValue');
  }

  void debugLog(String message) {
    // 仅在 debug 模式输出
    debugPrint('[Provider] $message');
  }
}
