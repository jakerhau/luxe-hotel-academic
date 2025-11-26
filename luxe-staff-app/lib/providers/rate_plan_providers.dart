// ============================================
// LUXE STAFF APP - Rate Plan Providers
// Riverpod state management for Rate Plans
// ============================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ho_su_connect/models/rate_plan.dart';
import 'package:ho_su_connect/services/api_client.dart';
import 'package:ho_su_connect/services/rate_plan_service.dart';

final apiClientProvider = Provider((ref) => ApiClient());

final ratePlanServiceProvider = Provider((ref) {
  final api = ref.watch(apiClientProvider);
  return RatePlanService(api);
});

class RatePlansNotifier extends AsyncNotifier<List<RatePlan>> {
  late RatePlanService _service;
  int _hotelId = 0;

  @override
  Future<List<RatePlan>> build() async {
    _service = ref.watch(ratePlanServiceProvider);
    return [];
  }

  Future<void> setHotelId(int hotelId) async {
    _hotelId = hotelId;
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _service.getAll(hotelId));
  }

  Future<void> initialize(int hotelId) async => setHotelId(hotelId);

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _service.getAll(_hotelId));
  }

  Future<void> addRatePlan(RatePlan rp) async {
    try {
      final created = await _service.create(_hotelId, rp);
      state.whenData((list) => state = AsyncValue.data([...list, created]));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> updateRatePlan(int id, RatePlan rp) async {
    try {
      final updated = await _service.update(_hotelId, id, rp);
      state.whenData((list) {
        final idx = list.indexWhere((r) => r.id == id);
        if (idx != -1) {
          final newList = [...list];
          newList[idx] = updated;
          state = AsyncValue.data(newList);
        }
      });
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> deleteRatePlan(int id) async {
    try {
      await _service.deleteById(_hotelId, id);
      state.whenData((list) {
        final newList = list.where((r) => r.id != id).toList();
        state = AsyncValue.data(newList);
      });
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final ratePlansProvider =
    AsyncNotifierProvider<RatePlansNotifier, List<RatePlan>>(
      () => RatePlansNotifier(),
    );
