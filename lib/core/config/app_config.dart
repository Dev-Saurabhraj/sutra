/// Build-time configuration. Override with `--dart-define=API_BASE_URL=...`.
abstract final class AppConfig {
  static const _apiOverride = String.fromEnvironment('API_BASE_URL');

  static String get apiBaseUrl {
    if (_apiOverride.isNotEmpty) return _apiOverride;
    // This PC's Wi-Fi address, so a phone on the same network reaches the dev server.
    // If the PC's IP changes, update it here or pass --dart-define=API_BASE_URL=...
    // (the Android emulator would use http://10.0.2.2:4000 instead).
    return 'http://192.168.1.17:4000';
  }
}
