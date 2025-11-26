class Rate {
  final int id;
  final int hotelId;
  final int roomTypeId;
  final String roomTypeName;
  final int ratePlanId;
  final String ratePlanName;
  final DateTime date;
  final double price;
  final String currency;

  Rate({
    required this.id,
    required this.hotelId,
    required this.roomTypeId,
    required this.roomTypeName,
    required this.ratePlanId,
    required this.ratePlanName,
    required this.date,
    required this.price,
    required this.currency,
  });

  factory Rate.fromJson(Map<String, dynamic> json) {
    return Rate(
      id: json['id'] as int? ?? 0,
      hotelId: json['hotelId'] as int? ?? 0,
      roomTypeId: json['roomTypeId'] as int? ?? 0,
      roomTypeName: json['roomTypeName'] as String? ?? '',
      ratePlanId: json['ratePlanId'] as int? ?? 0,
      ratePlanName: json['ratePlanName'] as String? ?? '',
      date: json['date'] != null
          ? DateTime.parse(json['date'] as String)
          : DateTime.now(),
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency'] as String? ?? 'VND',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'hotelId': hotelId,
      'roomTypeId': roomTypeId,
      'roomTypeName': roomTypeName,
      'ratePlanId': ratePlanId,
      'ratePlanName': ratePlanName,
      'date': date.toIso8601String().split('T')[0],
      'price': price,
      'currency': currency,
    };
  }

  Rate copyWith({
    int? id,
    int? hotelId,
    int? roomTypeId,
    String? roomTypeName,
    int? ratePlanId,
    String? ratePlanName,
    DateTime? date,
    double? price,
    String? currency,
  }) {
    return Rate(
      id: id ?? this.id,
      hotelId: hotelId ?? this.hotelId,
      roomTypeId: roomTypeId ?? this.roomTypeId,
      roomTypeName: roomTypeName ?? this.roomTypeName,
      ratePlanId: ratePlanId ?? this.ratePlanId,
      ratePlanName: ratePlanName ?? this.ratePlanName,
      date: date ?? this.date,
      price: price ?? this.price,
      currency: currency ?? this.currency,
    );
  }

  @override
  String toString() =>
      'Rate(id: $id, roomTypeName: $roomTypeName, '
      'ratePlanName: $ratePlanName, date: $date, price: $price, currency: $currency)';
}
