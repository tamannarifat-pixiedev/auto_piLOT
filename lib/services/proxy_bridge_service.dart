import 'package:flutter/services.dart';
import '../models/models.dart';

class ProxyBridgeResult {
  const ProxyBridgeResult({
    required this.supported,
    required this.active,
    this.message = '',
  });

  final bool supported;
  final bool active;
  final String message;
}

/// Optional native Android bridge for fail-closed WebView proxy routing.
/// Channel name matches `flutter_app/android_bridge/MainActivity_sample.kt`.
class ProxyBridgeService {
  static const _channel = MethodChannel('com.aistudio.autopilot/proxy_bridge');

  static Future<ProxyBridgeResult> applyProxy(ProxyProfile? proxy) async {
    try {
      final ok = await _channel.invokeMethod<bool>(
        'applyUpstreamProxy',
        proxy == null
            ? null
            : {
                'host': proxy.host,
                'port': proxy.port,
                'username': proxy.username,
                'password': proxy.password,
                'protocol': proxy.protocol,
              },
      );
      return ProxyBridgeResult(
        supported: true,
        active: ok ?? false,
        message: (ok ?? false) ? 'Proxy bridge active' : 'Proxy override failed',
      );
    } on MissingPluginException {
      return const ProxyBridgeResult(
        supported: false,
        active: false,
        message: 'Native proxy bridge not attached yet (see android_bridge/ in README.md).',
      );
    } catch (e) {
      return ProxyBridgeResult(
        supported: false,
        active: false,
        message: e.toString(),
      );
    }
  }

  static Future<void> clearOverride() async {
    try {
      await _channel.invokeMethod<void>('clearOverride');
    } on MissingPluginException {
      // Safe no-op when optional native bridge is not attached
    }
  }
}
