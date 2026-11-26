abstract class ApiConstants {
  /// Base URL of the backend API.
  ///
  /// Injected at build time with `--dart-define`, e.g.:
  ///   flutter build web --dart-define=BACKEND_HOST=https://api.example.com/api
  ///
  /// CI passes this from the `BACKEND_HOST` GitHub secret. The default is kept
  /// for local development so plain `flutter run` still works out of the box.
  static const String baseUrl = String.fromEnvironment(
    'BACKEND_HOST',
    defaultValue: 'http://localhost:8000/api',
  );

  // ── Auth ────────────────────────────────────────────────────────────────
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String logout = '/auth/logout';
  static const String refreshToken = '/auth/refresh-token';
  static const String generateOtp = '/auth/otp';
  static const String validateOtp = '/auth/otp-validate';
  static const String requestResetPassword = '/auth/request-reset-password';
  static const String verifyResetPassword = '/auth/verify-reset-password';

  // ── User ────────────────────────────────────────────────────────────────
  static const String usersMe = '/users/me';
  static const String userSubscription = '/users/subscription';
  static String userById(int userId) => '/users/$userId';

  // ── Chats ───────────────────────────────────────────────────────────────
  static const String chats = '/chat';
  static String chatById(String uid) => '/chat/$uid';
  static String chatMessages(String uid) => '/chat/$uid/message';

  // ── Feature ─────────────────────────────────────────────────────────────
  static const String features = '/feature';

  // ── Plan ────────────────────────────────────────────────────────────────
  static const String plans = '/plan';
  static const String planFeatures = '/plan/feature';
  static String planFeatureById(int id) => '/plan/feature/$id';
  static String planById(int id) => '/plan/$id';

  // ── Title ───────────────────────────────────────────────────────────────
  static const String titleDiscover = '/title/discover';
  static const String titleSearch = '/title/search';
  static String titleImdbId(String imdbId) => '/title/$imdbId';

  // ── Billing ─────────────────────────────────────────────────────────────
  static const String pricing = '/billing/pricing';
  static const String checkout = '/billing/checkout';

  // ── Storage keys ────────────────────────────────────────────────────────
  static const String kAccessToken = 'access_token';
  static const String kRefreshToken = 'refresh_token';
  static const String kUserId = 'user_id';
}
