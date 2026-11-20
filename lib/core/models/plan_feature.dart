/// Plan ↔ Feature mapping returned by `POST /plan/feature`.
class PlanFeature {
  final int id;
  final int planId;
  final int featureId;
  final int usageLimit;
  final DateTime? createdAt;

  const PlanFeature({
    required this.id,
    required this.planId,
    required this.featureId,
    required this.usageLimit,
    this.createdAt,
  });

  factory PlanFeature.fromJson(Map<String, dynamic> json) => PlanFeature(
    id: _asInt(json['id'] ?? json['plan_feature_id']) ?? 0,
    planId: _asInt(json['plan_id']) ?? 0,
    featureId: _asInt(json['feature_id'] ?? json['id']) ?? 0,
    usageLimit: _asInt(json['usage_limit']) ?? 0,
    createdAt: _asDate(json['created_at']),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'plan_id': planId,
    'feature_id': featureId,
    'usage_limit': usageLimit,
    'created_at': createdAt?.toIso8601String(),
  };
}

/// A feature attached to a plan, as returned inside
/// `GET /plan/feature` → `features[]`.
class PlanFeatureDetail {
  final int planFeatureId;
  final int id;
  final String name;
  final String description;
  final int quantity;
  final String unit;
  final DateTime? createdAt;

  const PlanFeatureDetail({
    required this.planFeatureId,
    required this.id,
    required this.name,
    required this.description,
    required this.quantity,
    required this.unit,
    this.createdAt,
  });

  factory PlanFeatureDetail.fromJson(Map<String, dynamic> json) =>
      PlanFeatureDetail(
        planFeatureId: _asInt(json['plan_feature_id']) ?? 0,
        id: _asInt(json['id']) ?? 0,
        name: (json['name'] ?? '').toString(),
        description: (json['description'] ?? '').toString(),
        quantity: _asInt(json['quantity']) ?? 0,
        unit: (json['unit'] ?? 'request').toString(),
        createdAt: _asDate(json['created_at']),
      );

  String get quantityLabel {
    final plural = switch (unit) {
      'tokens' => 'tokens',
      'characters' => 'characters',
      _ => quantity == 1 ? 'request' : 'requests',
    };
    return '$quantity $plural';
  }
}

/// A plan together with its features, as returned by
/// `GET /plan/feature` and `GET /billing/pricing`.
class PlanWithFeatures {
  final int planId;
  final int authorId;
  final String name;
  final double priceAmount;
  final String priceCurrency;
  final String benefit;
  final String status;
  final String planBillingType;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<PlanFeatureDetail> features;

  const PlanWithFeatures({
    required this.planId,
    required this.authorId,
    required this.name,
    required this.priceAmount,
    required this.priceCurrency,
    required this.benefit,
    required this.status,
    required this.planBillingType,
    this.createdAt,
    this.updatedAt,
    this.features = const [],
  });

  factory PlanWithFeatures.fromJson(Map<String, dynamic> json) =>
      PlanWithFeatures(
        planId: _asInt(json['plan_id'] ?? json['id']) ?? 0,
        authorId: _asInt(json['author_id']) ?? 0,
        name: (json['name'] ?? '').toString(),
        priceAmount: _asDouble(json['price_amount'] ?? json['price']) ?? 0,
        priceCurrency: (json['price_currency'] ?? 'INR').toString(),
        benefit: (json['benefit'] ?? json['description'] ?? '').toString(),
        status: (json['status'] ?? 'active').toString(),
        planBillingType: (json['plan_billing_type'] ?? 'monthly').toString(),
        createdAt: _asDate(json['created_at']),
        updatedAt: _asDate(json['updated_at'] ?? json['update_at']),
        features:
            (json['features'] as List<dynamic>?)
                ?.map(
                  (e) => PlanFeatureDetail.fromJson(
                    Map<String, dynamic>.from(e as Map),
                  ),
                )
                .toList() ??
            const [],
      );

  bool get isActive => status == 'active';

  String get priceLabel {
    final amount = priceAmount.toStringAsFixed(2);
    final currency = priceCurrency.isEmpty ? 'INR' : priceCurrency;
    return '$currency $amount';
  }

  String get billingSuffix => planBillingType == 'yearly' ? 'year' : 'month';
}

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '');
}

double? _asDouble(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '');
}

DateTime? _asDate(dynamic value) =>
    value == null ? null : DateTime.tryParse(value.toString());
