/// Build-time configuration. Override with `--dart-define=API_BASE_URL=...`.
abstract final class AppConfig {
  static const _apiOverride = String.fromEnvironment('API_BASE_URL');

  /// The API's fixed public address through ngrok (`npm run tunnel` in backend/), so a phone
  /// reaches the PC from any network and a changed Wi-Fi IP doesn't matter.
  static const _tunnelUrl = 'https://siren-numerate-slaw.ngrok-free.dev';

  static String get apiBaseUrl {
    if (_apiOverride.isNotEmpty) return _apiOverride;
    // Without the tunnel: --dart-define=API_BASE_URL=http://<PC's Wi-Fi IP>:4000
    // (the Android emulator would use http://10.0.2.2:4000).
    return _tunnelUrl;
  }

  /// Sent with every API and image request. ngrok's free plan shows a warning page to browsers
  /// instead of the response unless this header is set; any other host ignores it.
  static const apiHeaders = {'ngrok-skip-browser-warning': '1'};
}
