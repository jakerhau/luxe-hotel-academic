// ============================================
// LUXE STAFF APP - Hotel Model
// ============================================

class Hotel {
  final int id;
  final String name;
  final String city;
  final String? address;
  final String? contactPhone;
  final String? contactEmail;
  final String? timezone;
  final String? currency;
  final String? hotelDescription;
  final List<String>? amenities;
  final String? coverImage;
  final List<String>? galleryImages;
  final Map<String, dynamic>? taxConfigJson;
  final String status; // ACTIVE | INACTIVE | DELETED
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Hotel({
    required this.id,
    required this.name,
    required this.city,
    this.address,
    this.contactPhone,
    this.contactEmail,
    this.timezone,
    this.currency,
    this.hotelDescription,
    this.amenities,
    this.coverImage,
    this.galleryImages,
    this.taxConfigJson,
    this.status = 'ACTIVE',
    this.createdAt,
    this.updatedAt,
  });

  Hotel copyWith({
    int? id,
    String? name,
    String? city,
    String? address,
    String? contactPhone,
    String? contactEmail,
    String? timezone,
    String? currency,
    String? hotelDescription,
    List<String>? amenities,
    String? coverImage,
    List<String>? galleryImages,
    Map<String, dynamic>? taxConfigJson,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Hotel(
      id: id ?? this.id,
      name: name ?? this.name,
      city: city ?? this.city,
      address: address ?? this.address,
      contactPhone: contactPhone ?? this.contactPhone,
      contactEmail: contactEmail ?? this.contactEmail,
      timezone: timezone ?? this.timezone,
      currency: currency ?? this.currency,
      hotelDescription: hotelDescription ?? this.hotelDescription,
      amenities: amenities ?? this.amenities,
      coverImage: coverImage ?? this.coverImage,
      galleryImages: galleryImages ?? this.galleryImages,
      taxConfigJson: taxConfigJson ?? this.taxConfigJson,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory Hotel.fromJson(Map<String, dynamic> json) {
    return Hotel(
      id: json['id'] as int,
      name: json['name'] as String,
      city: (json['city'] ?? '') as String,
      address: json['address'] as String?,
      contactPhone: json['contactPhone'] as String?,
      contactEmail: json['contactEmail'] as String?,
      timezone: json['timezone'] as String?,
      currency: json['currency'] as String?,
      hotelDescription:
          json['hotelDescription'] as String? ??
          json['hotel_description'] as String?,
      amenities: (json['amenities'] as List?)
          ?.map((e) => e.toString())
          .toList(),
      coverImage:
          json['coverImage'] as String? ?? json['cover_image'] as String?,
      galleryImages:
          (json['galleryImages'] as List?)?.map((e) => e.toString()).toList() ??
          (json['gallery_images'] is List
              ? (json['gallery_images'] as List)
                    .map((e) => e.toString())
                    .toList()
              : null),
      taxConfigJson:
          (json['taxConfigJson'] as Map<String, dynamic>?) ??
          (json['tax_config_json'] as Map<String, dynamic>?),
      status: (json['status'] as String?) ?? 'ACTIVE',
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
      'name': name,
      'city': city,
      'address': address,
      'contactPhone': contactPhone,
      'contactEmail': contactEmail,
      'timezone': timezone,
      'currency': currency,
      'hotelDescription': hotelDescription,
      'amenities': amenities,
      'coverImage': coverImage,
      'galleryImages': galleryImages,
      'taxConfigJson': taxConfigJson,
      'status': status,
    };
  }

  @override
  String toString() =>
      'Hotel(id: $id, name: $name, city: $city, status: $status)';
}
