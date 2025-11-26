import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ho_su_connect/models/rate.dart';
import 'package:ho_su_connect/services/api_client.dart';
import 'package:ho_su_connect/services/rate_service.dart';

final apiClientProvider = Provider((ref) => ApiClient());

final rateServiceProvider = Provider((ref) {
  final api = ref.watch(apiClientProvider);
  return RateService(api);
});

class RatesNotifier extends AsyncNotifier<List<Rate>> {
  late RateService _service;
  int _hotelId = 0;

  @override
  Future<List<Rate>> build() async {
    _service = ref.watch(rateServiceProvider);
    return [];
  }

  Future<void> setHotelId(int hotelId) async {
    _hotelId = hotelId;
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _service.getAllRates(hotelId));
  }

  void initialize(int hotelId) {
    setHotelId(hotelId);
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _service.getAllRates(_hotelId));
  }

  Future<void> addRate(Rate rate) async {
    final newRate = await _service.createRate(
      hotelId: _hotelId,
      roomTypeId: rate.roomTypeId,
      ratePlanId: rate.ratePlanId,
      date: rate.date,
      price: rate.price,
      currency: rate.currency,
    );

    state = state.whenData((rates) => [...rates, newRate]);
  }

  Future<void> updateRate(int rateId, Rate rate) async {
    final updated = await _service.updateRate(
      _hotelId,
      rateId,
      price: rate.price,
      currency: rate.currency,
    );

    state = state.whenData(
      (rates) => rates.map((r) => r.id == rateId ? updated : r).toList(),
    );
  }

  Future<void> deleteRate(int rateId) async {
    await _service.deleteRate(_hotelId, rateId);

    state = state.whenData(
      (rates) => rates.where((r) => r.id != rateId).toList(),
    );
  }
}

final ratesProvider = AsyncNotifierProvider<RatesNotifier, List<Rate>>(() {
  return RatesNotifier();
});
