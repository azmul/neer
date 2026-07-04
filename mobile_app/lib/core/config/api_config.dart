import 'package:flutter/foundation.dart' show kIsWeb, defaultTargetPlatform, TargetPlatform;

/// Base URL for the Gin backend.
///
/// Resolution order:
/// 1. `--dart-define=API_BASE_URL=...` (wins everywhere — use for real devices,
///    staging, etc.);
/// 2. otherwise a sensible local default per platform: the Android emulator
///    reaches the host machine at `10.0.2.2`, everything else at `localhost`.
class ApiConfig {
  const ApiConfig._();

  static const String _override =
      String.fromEnvironment('API_BASE_URL', defaultValue: '');

  static String get baseUrl {
    if (_override.isNotEmpty) return _override;
    return '$_defaultHost:8080';
  }

  static String get _defaultHost {
    // Web + iOS simulator + desktop all reach the host as localhost.
    if (kIsWeb) return 'http://localhost';
    // The Android emulator maps the host loopback to 10.0.2.2.
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2';
    }
    return 'http://localhost';
  }
}
