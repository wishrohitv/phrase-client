import 'package:web/web.dart' as web;

/// WebCrypto (used by `flutter_secure_storage` on web) is only exposed by
/// browsers in "secure contexts" — i.e. `https://` or `http://localhost`.
/// Serving `build/web` from any other plain-HTTP origin makes the plugin throw
/// `UnsupportedError: FlutterSecureStorageWeb only works in secure contexts`.
///
/// In that case we transparently fall back to browser `localStorage` so the
/// app still runs (handy for LAN/dev servers). The values are NOT encrypted in
/// this mode — deploy over HTTPS in production to keep the encrypted path.
web.Storage? get _storage {
  try {
    return web.window.localStorage;
  } catch (_) {
    // localStorage can be blocked (sandboxed iframe / disabled storage).
    return null;
  }
}

bool get canUseSecureStorage => web.window.isSecureContext;

Future<String?> insecureRead(String key) async => _storage?.getItem(key);

Future<void> insecureWrite(String key, String value) async =>
    _storage?.setItem(key, value);

Future<void> insecureDelete(String key) async => _storage?.removeItem(key);
