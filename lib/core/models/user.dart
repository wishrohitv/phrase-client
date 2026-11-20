class User {
  final int id;
  final String email;
  final String? name;
  final String? provider;
  final bool isVerified;
  final String? accountStatus;
  final String role;
  final String? nativeLanguage;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  // Admin-only fields (`GET /users/{id}`)
  final bool? isDeleted;
  final DateTime? deletedAt;
  final bool? isSuspended;
  final DateTime? suspensionStartDate;
  final String? suspensionReason;
  final DateTime? suspensionEndDate;

  const User({
    required this.id,
    required this.email,
    this.name,
    this.provider,
    required this.isVerified,
    this.accountStatus,
    required this.role,
    this.nativeLanguage,
    this.createdAt,
    this.updatedAt,
    this.isDeleted,
    this.deletedAt,
    this.isSuspended,
    this.suspensionStartDate,
    this.suspensionReason,
    this.suspensionEndDate,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: _asInt(json['id']) ?? 0,
    email: (json['email'] ?? '').toString(),
    name: json['name'] as String?,
    provider: json['provider']?.toString(),
    isVerified: json['is_verified'] as bool? ?? false,
    accountStatus: json['account_status']?.toString(),
    role: json['role']?.toString() ?? 'user',
    nativeLanguage: json['native_language']?.toString(),
    createdAt: _asDate(json['created_at']),
    updatedAt: _asDate(json['updated_at']),
    isDeleted: json['is_deleted'] as bool?,
    deletedAt: _asDate(json['deleted_at']),
    isSuspended: json['is_suspended'] as bool?,
    suspensionStartDate: _asDate(json['suspension_start_date']),
    suspensionReason: json['suspension_reason']?.toString(),
    suspensionEndDate: _asDate(json['suspension_end_date']),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'name': name,
    'provider': provider,
    'is_verified': isVerified,
    'account_status': accountStatus,
    'role': role,
    'native_language': nativeLanguage,
    'created_at': createdAt?.toIso8601String(),
    'updated_at': updatedAt?.toIso8601String(),
  };

  User copyWith({
    int? id,
    String? email,
    String? name,
    String? provider,
    bool? isVerified,
    String? accountStatus,
    String? role,
    String? nativeLanguage,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => User(
    id: id ?? this.id,
    email: email ?? this.email,
    name: name ?? this.name,
    provider: provider ?? this.provider,
    isVerified: isVerified ?? this.isVerified,
    accountStatus: accountStatus ?? this.accountStatus,
    role: role ?? this.role,
    nativeLanguage: nativeLanguage ?? this.nativeLanguage,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    isDeleted: isDeleted,
    deletedAt: deletedAt,
    isSuspended: isSuspended,
    suspensionStartDate: suspensionStartDate,
    suspensionReason: suspensionReason,
    suspensionEndDate: suspensionEndDate,
  );

  /// Display name: uses name if available, otherwise email prefix
  String get displayName {
    if (name != null && name!.isNotEmpty) {
      return name ?? '';
    }
    return email.split('@').first;
  }

  /// Initials for avatar: first letters of name parts or email
  String get initials {
    if (name != null && name!.isNotEmpty) {
      final parts = (name ?? '').trim().split(RegExp(r'\s+'));
      if (parts.length >= 2) {
        return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
      }
      return parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase();
    }
    return email.substring(0, email.length >= 2 ? 2 : 1).toUpperCase();
  }
}

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '');
}

DateTime? _asDate(dynamic value) =>
    value == null ? null : DateTime.tryParse(value.toString());
