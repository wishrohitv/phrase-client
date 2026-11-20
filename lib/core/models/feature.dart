/// Feature/Services offered by the platform (chat, translation, …).
///
/// Mirrors `FeatureResponseSchema` from the backend:
/// `{ id: int, name, description, quantity, unit, created_at }`.
class Feature {
  final int id;
  final String name;
  final String description;
  final int quantity;
  final String unit;
  final DateTime? createdAt;

  const Feature({
    required this.id,
    required this.name,
    required this.description,
    required this.quantity,
    required this.unit,
    this.createdAt,
  });

  factory Feature.fromJson(Map<String, dynamic> json) => Feature(
    id: _asInt(json['id']) ?? 0,
    name: (json['name'] ?? json['title'] ?? '').toString(),
    description: (json['description'] ?? '').toString(),
    quantity: _asInt(json['quantity']) ?? 0,
    unit: (json['unit'] ?? 'request').toString(),
    createdAt: _asDate(json['created_at']),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'quantity': quantity,
    'unit': unit,
    'created_at': createdAt?.toIso8601String(),
  };

  /// Human-readable unit label, e.g. `1,000 requests`.
  String get quantityLabel {
    final formatted = _formatNumber(quantity);
    final plural = switch (unit) {
      'tokens' => 'tokens',
      'characters' => 'characters',
      _ => quantity == 1 ? 'request' : 'requests',
    };
    return '$formatted $plural';
  }

  Feature copyWith({
    int? id,
    String? name,
    String? description,
    int? quantity,
    String? unit,
    DateTime? createdAt,
  }) => Feature(
    id: id ?? this.id,
    name: name ?? this.name,
    description: description ?? this.description,
    quantity: quantity ?? this.quantity,
    unit: unit ?? this.unit,
    createdAt: createdAt ?? this.createdAt,
  );
}

int? _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '');
}

DateTime? _asDate(dynamic value) =>
    value == null ? null : DateTime.tryParse(value.toString());

String _formatNumber(int value) {
  final digits = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}
