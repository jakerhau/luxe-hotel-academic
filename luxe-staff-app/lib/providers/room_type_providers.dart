// ============================================
// LUXE STAFF APP - Room Type Providers
// Riverpod state management for Room Types
// ============================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ho_su_connect/models/room_type.dart';
import 'package:ho_su_connect/services/api_client.dart';
import 'package:ho_su_connect/services/room_type_service.dart';

// Provide ApiClient instance
final apiClientProvider = Provider((ref) {
  return ApiClient();
});

// Provide RoomTypeService instance
final roomTypeServiceProvider = Provider((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return RoomTypeService(apiClient);
});

// Notifier for managing room types state
class RoomTypesNotifier extends AsyncNotifier<List<RoomType>> {
  late RoomTypeService _service;
  int _hotelId = 0;

  @override
  Future<List<RoomType>> build() async {
    _service = ref.watch(roomTypeServiceProvider);
    // Initial state is empty - should be set via setHotelId
    return [];
  }

  /// Set hotel ID and load room types
  Future<void> setHotelId(int hotelId) async {
    _hotelId = hotelId;
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _service.getAll(hotelId));
  }

  /// Initialize (alias for setHotelId)
  Future<void> initialize(int hotelId) async {
    await setHotelId(hotelId);
  }

  /// Refresh room types list
  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _service.getAll(_hotelId));
  }

  /// Add new room type
  Future<void> addRoomType(RoomType roomType) async {
    try {
      final created = await _service.create(_hotelId, roomType);
      state.whenData((list) {
        state = AsyncValue.data([...list, created]);
      });
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Update existing room type
  Future<void> updateRoomType(int id, RoomType roomType) async {
    try {
      final updated = await _service.update(_hotelId, id, roomType);
      state.whenData((list) {
        final index = list.indexWhere((rt) => rt.id == id);
        if (index != -1) {
          final newList = [...list];
          newList[index] = updated;
          state = AsyncValue.data(newList);
        }
      });
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Delete room type
  Future<void> deleteRoomType(int id) async {
    try {
      await _service.deleteById(_hotelId, id);
      state.whenData((list) {
        final newList = list.where((rt) => rt.id != id).toList();
        state = AsyncValue.data(newList);
      });
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

// Riverpod provider for room types
final roomTypesProvider =
    AsyncNotifierProvider<RoomTypesNotifier, List<RoomType>>(
      () => RoomTypesNotifier(),
    );
