class PlanFeature {
  final String id;
  final String planId;
  final String featureId;
  final DateTime? createdAt;

  const PlanFeature({
    required this.id,
    required this.planId,
    required this.featureId,
    this.createdAt,
  });

  factory PlanFeature.fromJson(Map<String, dynamic> json) => PlanFeature(
    id: json['id'] as String,
    planId: json['plan_id'] as String,
    featureId: json['feature_id'] as String,
    createdAt: json['created_at'] != null
        ? DateTime.tryParse(json['created_at'].toString())
        : null,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'plan_id': planId,
    'feature_id': featureId,
    'created_at': createdAt?.toIso8601String(),
  };

  PlanFeature copyWith({
    String? id,
    String? planId,
    String? featureId,
    DateTime? createdAt,
  }) => PlanFeature(
    id: id ?? this.id,
    planId: planId ?? this.planId,
    featureId: featureId ?? this.featureId,
    createdAt: createdAt ?? this.createdAt,
  );
}
