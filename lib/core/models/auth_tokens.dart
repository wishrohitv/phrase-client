class AuthTokens {
  final String accessToken;
  final String refreshToken;
  final int userId;

  const AuthTokens({
    required this.accessToken,
    required this.refreshToken,
    required this.userId,
  });

  factory AuthTokens.fromJson(Map<String, dynamic> json) => AuthTokens(
    accessToken: json['access_token'] as String,
    refreshToken: json['refresh_token'] as String,
    userId: (json['user_id'] as num).toInt(),
  );
}

class ChatSession {
  final String uid;
  final String? title;
  final DateTime? updatedAt;
  final DateTime? createdAt;

  const ChatSession({
    required this.uid,
    this.title,
    this.updatedAt,
    this.createdAt,
  });

  factory ChatSession.fromJson(Map<String, dynamic> json) => ChatSession(
    uid: json['uid'] as String,
    title: json['title'] as String?,
    updatedAt: json['updated_at'] != null
        ? DateTime.tryParse(json['updated_at'].toString())
        : null,
    createdAt: json['created_at'] != null
        ? DateTime.tryParse(json['created_at'].toString())
        : null,
  );

  /// Used for keyset pagination.
  double? get updatedAtUnix {
    final date = updatedAt;
    return date == null ? null : date.millisecondsSinceEpoch / 1000;
  }
}

/// One page of a keyset-paginated backend response.
class Page<T> {
  final List<T> items;
  final bool hasMore;
  final String? afterUid;
  final double? afterDate;

  const Page({
    required this.items,
    required this.hasMore,
    this.afterUid,
    this.afterDate,
  });

  static Page<T> empty<T>() =>
      Page<T>(items: const [], hasMore: false);

  static Page<T> fromJson<T>(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) parse,
  ) {
    final rawItems = json['items'];
    final items = rawItems is List
        ? rawItems
              .whereType<Map>()
              .map((e) => parse(Map<String, dynamic>.from(e)))
              .toList()
        : <T>[];
    final afterUid = json['after_uid']?.toString();
    final afterDate = json['after_date'];
    return Page<T>(
      items: items,
      hasMore: json['has_more'] as bool? ?? false,
      afterUid: afterUid,
      afterDate: afterDate is num
          ? afterDate.toDouble()
          : double.tryParse(afterDate?.toString() ?? ''),
    );
  }
}
