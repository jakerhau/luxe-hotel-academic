import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ho_su_connect/models/booking.dart';
import 'package:ho_su_connect/services/booking_service.dart';

final bookingServiceProvider = Provider<BookingService>((ref) {
  return BookingService();
});

// Provider for search results
class SearchBookingsNotifier extends AsyncNotifier<List<Booking>> {
  final BookingService _service = BookingService();

  @override
  Future<List<Booking>> build() async {
    return [];
  }

  Future<void> search(String keyword) async {
    if (keyword.trim().isEmpty) {
      state = const AsyncData([]);
      return;
    }

    state = const AsyncLoading();
    try {
      final bookings = await _service.searchBookings(keyword);
      state = AsyncData(bookings);
    } catch (e, stack) {
      state = AsyncError(e, stack);
    }
  }

  void clear() {
    state = const AsyncData([]);
  }
}

final searchBookingsProvider =
    AsyncNotifierProvider<SearchBookingsNotifier, List<Booking>>(() {
      return SearchBookingsNotifier();
    });

// Provider for arrivals (check-in today)
class ArrivalsNotifier extends AsyncNotifier<List<Booking>> {
  final BookingService _service = BookingService();

  @override
  Future<List<Booking>> build() async {
    return await _service.getArrivals();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    try {
      final bookings = await _service.getArrivals();
      state = AsyncData(bookings);
    } catch (e, stack) {
      state = AsyncError(e, stack);
    }
  }
}

final arrivalsProvider = AsyncNotifierProvider<ArrivalsNotifier, List<Booking>>(
  () {
    return ArrivalsNotifier();
  },
);

// Provider for in-house guests
class InHouseNotifier extends AsyncNotifier<List<Booking>> {
  final BookingService _service = BookingService();

  @override
  Future<List<Booking>> build() async {
    return await _service.getInHouse();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    try {
      final bookings = await _service.getInHouse();
      state = AsyncData(bookings);
    } catch (e, stack) {
      state = AsyncError(e, stack);
    }
  }
}

final inHouseProvider = AsyncNotifierProvider<InHouseNotifier, List<Booking>>(
  () {
    return InHouseNotifier();
  },
);

// Provider for departures (check-out today)
class DeparturesNotifier extends AsyncNotifier<List<Booking>> {
  final BookingService _service = BookingService();

  @override
  Future<List<Booking>> build() async {
    return await _service.getDepartures();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    try {
      final bookings = await _service.getDepartures();
      state = AsyncData(bookings);
    } catch (e, stack) {
      state = AsyncError(e, stack);
    }
  }
}

final departuresProvider =
    AsyncNotifierProvider<DeparturesNotifier, List<Booking>>(() {
      return DeparturesNotifier();
    });
