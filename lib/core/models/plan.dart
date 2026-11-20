/// Subscription plan.
///
/// Mirrors `PlansResponseSchema` from the backend:
/// `{ id: int, author_id, name, price_amount, price_currency, benefit,
///    status, plan_billing_type, created_at, updated_at }`.
class Plan {
  final int id;
  final int authorId;
  final String name;
  final double priceAmount;
  final String priceCurrency;
  final String benefit;
  final String status; // active | discountinued
  final String planBillingType; // monthly | yearly
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Plan({
    required this.id,
    required this.authorId,
    required this.name,
    required this.priceAmount,
    required this.priceCurrency,
    required this.benefit,
    required this.status,
    required this.planBillingType,
    this.createdAt,
    this.updatedAt,
  });

  factory Plan.fromJson(Map<String, dynamic> json) => Plan(
    id: _asInt(json['id'] ?? json['plan_id']) ?? 0,
    authorId: _asInt(json['author_id']) ?? 0,
    name: (json['name'] ?? '').toString(),
    priceAmount: _asDouble(json['price_amount'] ?? json['price']) ?? 0,
    priceCurrency: (json['price_currency'] ?? 'INR').toString(),
    benefit: (json['benefit'] ?? json['description'] ?? '').toString(),
    status: (json['status'] ?? 'active').toString(),
    planBillingType: (json['plan_billing_type'] ?? 'monthly').toString(),
    createdAt: _asDate(json['created_at']),
    updatedAt: _asDate(json['updated_at'] ?? json['update_at']),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'author_id': authorId,
    'name': name,
    'price_amount': priceAmount,
    'price_currency': priceCurrency,
    'benefit': benefit,
    'status': status,
    'plan_billing_type': planBillingType,
    'created_at': createdAt?.toIso8601String(),
    'updated_at': updatedAt?.toIso8601String(),
  };

  bool get isActive => status == 'active';

  String get billingSuffix => planBillingType == 'yearly' ? 'year' : 'month';

  String get priceLabel {
    final amount = priceAmount.toStringAsFixed(2);
    return '$priceCurrency $amount / $billingSuffix';
  }

  Plan copyWith({
    int? id,
    int? authorId,
    String? name,
    double? priceAmount,
    String? priceCurrency,
    String? benefit,
    String? status,
    String? planBillingType,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Plan(
    id: id ?? this.id,
    authorId: authorId ?? this.authorId,
    name: name ?? this.name,
    priceAmount: priceAmount ?? this.priceAmount,
    priceCurrency: priceCurrency ?? this.priceCurrency,
    benefit: benefit ?? this.benefit,
    status: status ?? this.status,
    planBillingType: planBillingType ?? this.planBillingType,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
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
