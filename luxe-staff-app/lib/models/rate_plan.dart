// ============================================
// LUXE STAFF APP - Rate Plan Model
// ============================================

import 'dart:convert';

class RatePlan {
  final int id;
  final int hotelId;
  final String code;
  final String name;
  final Map<String, dynamic>? policyJson;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  RatePlan({
    required this.id,
    required this.hotelId,
    required this.code,
    required this.name,
    this.policyJson,
    this.createdAt,
    this.updatedAt,
  });

  RatePlan copyWith({
    int? id,
    int? hotelId,
    String? code,
    String? name,
    Map<String, dynamic>? policyJson,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return RatePlan(
      id: id ?? this.id,
      hotelId: hotelId ?? this.hotelId,
      code: code ?? this.code,
      name: name ?? this.name,
      policyJson: policyJson ?? this.policyJson,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory RatePlan.fromJson(Map<String, dynamic> json) {
    // policyJson might be a JSON string or already a Map
    final rawPolicy = json['policyJson'];
    Map<String, dynamic>? policy;
    if (rawPolicy is String && rawPolicy.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawPolicy);
        if (decoded is Map<String, dynamic>) policy = decoded;
      } catch (_) {
        // fallback: leave as null
      }
    } else if (rawPolicy is Map) {
      policy = Map<String, dynamic>.from(rawPolicy);
    }

    return RatePlan(
      id: json['id'] as int,
      hotelId: json['hotelId'] as int? ?? json['hotel_id'] as int? ?? 0,
      code: (json['code'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      policyJson: policy,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'hotelId': hotelId,
      'code': code,
      'name': name,
      'policyJson': policyJson != null ? jsonEncode(policyJson) : null,
    };
  }

  @override
  String toString() => 'RatePlan(id: $id, code: $code, name: $name)';
}
