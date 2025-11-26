class RevenueUpdateItem {
  final DateTime date;
  final int roomTypeId;
  final int? ratePlanId;
  final double? rate;
  final int? inventory;
  final int? minLos;
  final int? maxLos;
  final bool? cta;
  final bool? ctd;
  final String? scope;

  RevenueUpdateItem({
    required this.date,
    required this.roomTypeId,
    this.ratePlanId,
    this.rate,
    this.inventory,
    this.minLos,
    this.maxLos,
    this.cta,
    this.ctd,
    this.scope,
  });

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String().split('T')[0],
      'roomTypeId': roomTypeId,
      if (ratePlanId != null) 'ratePlanId': ratePlanId,
      if (rate != null) 'rate': rate,
      if (inventory != null) 'inventory': inventory,
      if (minLos != null) 'minLos': minLos,
      if (maxLos != null) 'maxLos': maxLos,
      if (cta != null) 'cta': cta,
      if (ctd != null) 'ctd': ctd,
      if (scope != null) 'scope': scope,
    };
  }

  @override
  String toString() =>
      'RevenueUpdateItem(date: $date, roomTypeId: $roomTypeId, rate: $rate, inventory: $inventory)';
}

class RevenueUpdateRequest {
  final List<RevenueUpdateItem> updates;

  RevenueUpdateRequest({required this.updates});

  Map<String, dynamic> toJson() {
    return {'updates': updates.map((item) => item.toJson()).toList()};
  }
}
