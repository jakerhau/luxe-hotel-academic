// ============================================
// LUXE STAFF APP - Room Type Model
// ============================================

class RoomType {
  final int id;
  final int hotelId;
  final String code;
  final String name;
  final int capacity;
  final String? description;
  final List<String>? amenities;
  final String? coverImage;
  final List<String>? galleryImages;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  RoomType({
    required this.id,
    required this.hotelId,
    required this.code,
    required this.name,
    required this.capacity,
    this.description,
    this.amenities,
    this.coverImage,
    this.galleryImages,
    this.createdAt,
    this.updatedAt,
  });

  RoomType copyWith({
    int? id,
    int? hotelId,
    String? code,
    String? name,
    int? capacity,
    String? description,
    List<String>? amenities,
    String? coverImage,
    List<String>? galleryImages,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return RoomType(
      id: id ?? this.id,
      hotelId: hotelId ?? this.hotelId,
      code: code ?? this.code,
      name: name ?? this.name,
      capacity: capacity ?? this.capacity,
      description: description ?? this.description,
      amenities: amenities ?? this.amenities,
      coverImage: coverImage ?? this.coverImage,
      galleryImages: galleryImages ?? this.galleryImages,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory RoomType.fromJson(Map<String, dynamic> json) {
    return RoomType(
      id: json['id'] as int,
      hotelId: json['hotelId'] as int? ?? json['hotel_id'] as int? ?? 0,
      code: (json['code'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      capacity: json['capacity'] as int? ?? json['maxOccupancy'] as int? ?? 2,
      description: json['description'] as String?,
      amenities: (json['amenities'] as List?)
          ?.map((e) => e.toString())
          .toList(),
      coverImage: json['coverImage'] as String?,
      galleryImages: (json['galleryImages'] as List?)
          ?.map((e) => e.toString())
          .toList(),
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
      'capacity': capacity,
      'description': description,
      'amenities': amenities,
      'coverImage': coverImage,
      'galleryImages': galleryImages,
    };
  }

  @override
  String toString() =>
      'RoomType(id: $id, code: $code, name: $name, capacity: $capacity)';
}
