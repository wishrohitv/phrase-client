/// Native counterpart of `token_storage_fallback_web.dart`.
///
/// On native platforms `flutter_secure_storage` is always available, so the
/// insecure-context fallback is never used. These no-ops exist only so the
/// conditional import in `auth_service.dart` has the same API on every platform.
bool get canUseSecureStorage => true;

Future<String?> insecureRead(String key) async => null;
Future<void> insecureWrite(String key, String value) async {}
Future<void> insecureDelete(String key) async {}
