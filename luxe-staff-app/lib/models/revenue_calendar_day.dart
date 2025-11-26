import 'package:ho_su_connect/models/revenue_room_data.dart';

class RevenueCalendarDay {
  final DateTime date;
  final List<RevenueRoomData> rooms;

  RevenueCalendarDay({required this.date, required this.rooms});

  factory RevenueCalendarDay.fromJson(Map<String, dynamic> json) {
    return RevenueCalendarDay(
      date: DateTime.parse(json['date'] as String),
      rooms: (json['rooms'] as List<dynamic>)
          .map((room) => RevenueRoomData.fromJson(room as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String().split('T')[0],
      'rooms': rooms.map((room) => room.toJson()).toList(),
    };
  }

  RevenueCalendarDay copyWith({DateTime? date, List<RevenueRoomData>? rooms}) {
    return RevenueCalendarDay(
      date: date ?? this.date,
      rooms: rooms ?? this.rooms,
    );
  }

  @override
  String toString() =>
      'RevenueCalendarDay(date: $date, rooms: ${rooms.length})';
}
