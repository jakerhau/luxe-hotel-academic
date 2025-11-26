class RevenueRoomData {
  final int roomTypeId;
  final String roomTypeName;
  final double? rate;
  final String? currency;
  final int? inventory;
  final int? available;
  final int? booked;
  final int? minLos;
  final int? maxLos;
  final bool? cta;
  final bool? ctd;

  RevenueRoomData({
    required this.roomTypeId,
    required this.roomTypeName,
    this.rate,
    this.currency,
    this.inventory,
    this.available,
    this.booked,
    this.minLos,
    this.maxLos,
    this.cta,
    this.ctd,
  });

  factory RevenueRoomData.fromJson(Map<String, dynamic> json) {
    return RevenueRoomData(
      roomTypeId: json['roomTypeId'] as int? ?? 0,
      roomTypeName: json['roomTypeName'] as String? ?? '',
      rate: (json['rate'] as num?)?.toDouble(),
      currency: json['currency'] as String?,
      inventory: json['inventory'] as int?,
      available: json['available'] as int?,
      booked: json['booked'] as int?,
      minLos: json['minLos'] as int?,
      maxLos: json['maxLos'] as int?,
      cta: json['cta'] as bool?,
      ctd: json['ctd'] as bool?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'roomTypeId': roomTypeId,
      'roomTypeName': roomTypeName,
      if (rate != null) 'rate': rate,
      if (currency != null) 'currency': currency,
      if (inventory != null) 'inventory': inventory,
      if (available != null) 'available': available,
      if (booked != null) 'booked': booked,
      if (minLos != null) 'minLos': minLos,
      if (maxLos != null) 'maxLos': maxLos,
      if (cta != null) 'cta': cta,
      if (ctd != null) 'ctd': ctd,
    };
  }

  RevenueRoomData copyWith({
    int? roomTypeId,
    String? roomTypeName,
    double? rate,
    String? currency,
    int? inventory,
    int? available,
    int? booked,
    int? minLos,
    int? maxLos,
    bool? cta,
    bool? ctd,
  }) {
    return RevenueRoomData(
      roomTypeId: roomTypeId ?? this.roomTypeId,
      roomTypeName: roomTypeName ?? this.roomTypeName,
      rate: rate ?? this.rate,
      currency: currency ?? this.currency,
      inventory: inventory ?? this.inventory,
      available: available ?? this.available,
      booked: booked ?? this.booked,
      minLos: minLos ?? this.minLos,
      maxLos: maxLos ?? this.maxLos,
      cta: cta ?? this.cta,
      ctd: ctd ?? this.ctd,
    );
  }

  @override
  String toString() =>
      'RevenueRoomData(roomTypeId: $roomTypeId, roomTypeName: $roomTypeName, '
      'rate: $rate, inventory: $inventory, available: $available)';
}
