class Subscription {
  final int id;
  final int userId;
  final int planId;
  final String provider;
  final String? providerSubId;
  final String status;
  final int quantity;
  final DateTime? currentPeriodStart;
  final DateTime? currentPeriodEnd;
  final bool cancelAtPeriodEnd;
  final DateTime? canceledAt;
  final int version;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Subscription({
    required this.id,
    required this.userId,
    required this.planId,
    required this.provider,
    this.providerSubId,
    required this.status,
    required this.quantity,
    this.currentPeriodStart,
    this.currentPeriodEnd,
    required this.cancelAtPeriodEnd,
    this.canceledAt,
    required this.version,
    this.createdAt,
    this.updatedAt,
  });

  factory Subscription.fromJson(Map<String, dynamic> json) => Subscription(
    id: (json['id'] as num?)?.toInt() ?? 0,
    userId: (json['user_id'] as num?)?.toInt() ?? 0,
    planId: (json['plan_id'] as num?)?.toInt() ?? 0,
    provider: (json['provider'] ?? 'unknown').toString(),
    providerSubId: json['provider_sub_id']?.toString(),
    status: (json['status'] ?? 'active').toString(),
    quantity: (json['quantity'] as num?)?.toInt() ?? 1,
    currentPeriodStart: json['current_period_start'] != null
        ? DateTime.tryParse(json['current_period_start'].toString())
        : null,
    currentPeriodEnd: json['current_period_end'] != null
        ? DateTime.tryParse(json['current_period_end'].toString())
        : null,
    cancelAtPeriodEnd: json['cancel_at_period_end'] as bool? ?? false,
    canceledAt: json['canceled_at'] != null
        ? DateTime.tryParse(json['canceled_at'].toString())
        : null,
    version: (json['version'] as num?)?.toInt() ?? 1,
    createdAt: json['created_at'] != null
        ? DateTime.tryParse(json['created_at'].toString())
        : null,
    updatedAt: json['updated_at'] != null
        ? DateTime.tryParse(json['updated_at'].toString())
        : null,
  );

  bool get isActive => status == 'active' || status == 'trialing';

  String get statusLabel {
    final normalized = status.replaceAll('_', ' ');
    return normalized
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'plan_id': planId,
    'provider': provider,
    'provider_sub_id': providerSubId,
    'status': status,
    'quantity': quantity,
    'current_period_start': currentPeriodStart?.toIso8601String(),
    'current_period_end': currentPeriodEnd?.toIso8601String(),
    'cancel_at_period_end': cancelAtPeriodEnd,
    'canceled_at': canceledAt?.toIso8601String(),
    'version': version,
    'created_at': createdAt?.toIso8601String(),
    'updated_at': updatedAt?.toIso8601String(),
  };
}
