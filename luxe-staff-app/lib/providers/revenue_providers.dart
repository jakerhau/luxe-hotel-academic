import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ho_su_connect/models/revenue_calendar_day.dart';
import 'package:ho_su_connect/models/revenue_update_request.dart';
import 'package:ho_su_connect/services/revenue_service.dart';

final revenueServiceProvider = Provider<RevenueService>((ref) {
  return RevenueService();
});

class RevenueCalendarNotifier extends AsyncNotifier<List<RevenueCalendarDay>> {
  final RevenueService _service = RevenueService();
  int? _currentHotelId;
  String? _currentStartDate;
  String? _currentEndDate;

  @override
  Future<List<RevenueCalendarDay>> build() async {
    return [];
  }

  Future<void> loadCalendar(
    int hotelId,
    String startDate,
    String endDate,
  ) async {
    _currentHotelId = hotelId;
    _currentStartDate = startDate;
    _currentEndDate = endDate;

    state = const AsyncLoading();
    try {
      final calendar = await _service.getRevenueCalendar(
        hotelId,
        startDate,
        endDate,
      );
      state = AsyncData(calendar);
    } catch (e, stack) {
      state = AsyncError(e, stack);
    }
  }

  Future<void> refresh() async {
    if (_currentHotelId != null &&
        _currentStartDate != null &&
        _currentEndDate != null) {
      await loadCalendar(
        _currentHotelId!,
        _currentStartDate!,
        _currentEndDate!,
      );
    }
  }

  Future<void> updateRevenue(RevenueUpdateRequest updateRequest) async {
    if (_currentHotelId == null) return;

    try {
      await _service.updateRevenue(_currentHotelId!, updateRequest);
      await refresh();
    } catch (e, stack) {
      state = AsyncError(e, stack);
      rethrow;
    }
  }
}

final revenueCalendarProvider =
    AsyncNotifierProvider<RevenueCalendarNotifier, List<RevenueCalendarDay>>(
      () {
        return RevenueCalendarNotifier();
      },
    );
