class HotelService {
  final int? id;
  final int hotelId;
  final String name;
  final String? description;
  final String? coverImage;
  final String status; // AVAILABLE, FULL, DISABLED
  final double price;
  final String pricingModel; // PER_PERSON, PER_BOOKING, BUNDLE
  final int? maxCapacity;
  final double? bookingDiscount; // 0-100%
  final bool isActive;

  HotelService({
    this.id,
    required this.hotelId,
    required this.name,
    this.description,
    this.coverImage,
    required this.status,
    required this.price,
    required this.pricingModel,
    this.maxCapacity,
    this.bookingDiscount,
    this.isActive = true,
  });

  factory HotelService.fromJson(Map<String, dynamic> json) {
    return HotelService(
      id: json['id'] as int?,
      hotelId: json['hotelId'] as int,
      name: json['name'] as String,
      description: json['description'] as String?,
      coverImage: json['coverImage'] as String?,
      status: json['status'] as String,
      price: (json['price'] as num).toDouble(),
      pricingModel: json['pricingModel'] as String,
      maxCapacity: json['maxCapacity'] as int?,
      bookingDiscount: json['bookingDiscount'] != null
          ? (json['bookingDiscount'] as num).toDouble()
          : null,
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'hotelId': hotelId,
      'name': name,
      if (description != null) 'description': description,
      if (coverImage != null) 'coverImage': coverImage,
      'status': status,
      'price': price,
      'pricingModel': pricingModel,
      if (maxCapacity != null) 'maxCapacity': maxCapacity,
      if (bookingDiscount != null) 'bookingDiscount': bookingDiscount,
      'isActive': isActive,
    };
  }

  HotelService copyWith({
    int? id,
    int? hotelId,
    String? name,
    String? description,
    String? coverImage,
    String? status,
    double? price,
    String? pricingModel,
    int? maxCapacity,
    double? bookingDiscount,
    bool? isActive,
  }) {
    return HotelService(
      id: id ?? this.id,
      hotelId: hotelId ?? this.hotelId,
      name: name ?? this.name,
      description: description ?? this.description,
      coverImage: coverImage ?? this.coverImage,
      status: status ?? this.status,
      price: price ?? this.price,
      pricingModel: pricingModel ?? this.pricingModel,
      maxCapacity: maxCapacity ?? this.maxCapacity,
      bookingDiscount: bookingDiscount ?? this.bookingDiscount,
      isActive: isActive ?? this.isActive,
    );
  }

  String get statusDisplay {
    switch (status) {
      case 'AVAILABLE':
        return 'Có sẵn';
      case 'FULL':
        return 'Hết chỗ';
      case 'DISABLED':
        return 'Tắt';
      default:
        return status;
    }
  }

  String get pricingModelDisplay {
    switch (pricingModel) {
      case 'PER_PERSON':
        return 'Theo người';
      case 'PER_BOOKING':
        return 'Theo booking';
      case 'BUNDLE':
        return 'Gói';
      default:
        return pricingModel;
    }
  }
}
