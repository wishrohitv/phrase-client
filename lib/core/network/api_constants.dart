abstract class ApiConstants {
  // Change to your machine's LAN IP when testing on a physical device.
  static const String baseUrl = 'http://localhost:8000/api';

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
  static const String users = '/users';
  static const String userProfile = '/users/me';
  static String userById(String userId) => '/users/$userId';

  // ── Chats ───────────────────────────────────────────────────────────────
  static const String chats = '/chat';
  static String chatMessages(String uid) => '/chat/$uid/message';
  static String chatById(String uid) => '/chat/$uid';

  // ── Feature ─────────────────────────────────────────────────────────────
  static const String features = '/feature';
  static String featureById(String id) => '/feature/$id';

  // ── Plan ────────────────────────────────────────────────────────────────
  static const String plans = '/plan';
  static const String planFeatures = '/plan/feature';
  static String planFeatureById(String id) => '/plan/feature/$id';
  static String planById(String id) => '/plan/$id';

  // ── Title ───────────────────────────────────────────────────────────────
  static const String titleDiscover = '/title/discover';
  static const String titleSearch = '/title/search';
  static String titleImdbId(String id) => '/title/$id';

  // ── Webhooks ────────────────────────────────────────────────────────────
  static const String webhooks = '/webhooks';
  static const String webhooksPayment = '/webhooks/payment';

  // ── Storage keys ────────────────────────────────────────────────────────
  static const String kAccessToken = 'access_token';
  static const String kRefreshToken = 'refresh_token';
  static const String kUserId = 'user_id';
}
