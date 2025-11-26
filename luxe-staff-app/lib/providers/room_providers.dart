// ============================================
// HO_SU_CONNECT - Room Providers (Riverpod)
// ============================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ho_su_connect/models/room.dart';
import 'package:ho_su_connect/services/api_client.dart';
import 'package:ho_su_connect/services/room_service.dart';

/// Provider cho API Client
final apiClientProvider = Provider((ref) => ApiClient());

/// Provider cho Room Service
final roomServiceProvider = Provider((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return RoomService(apiClient);
});

/// State notifier cho danh sách phòng
class RoomsNotifier extends AsyncNotifier<List<Room>> {
  late RoomService _service;
  int _hotelId = 0;

  @override
  Future<List<Room>> build() async {
    // Khởi tạo service từ provider
    _service = ref.watch(roomServiceProvider);
    return [];
  }

  /// Thiết lập hotelId và tải dữ liệu
  Future<void> initialize(int hotelId) async {
    _hotelId = hotelId;
    await refresh();
  }

  /// Làm mới danh sách phòng
  Future<void> refresh() async {
    if (_hotelId == 0) return;
    state = await AsyncValue.guard(() => _service.getAll(_hotelId));
  }

  /// Lấy danh sách phòng trống
  Future<List<Room>> getAvailable() async {
    if (_hotelId == 0) return [];
    return _service.getAvailable(_hotelId);
  }

  /// Thêm phòng mới
  Future<void> addRoom(Room room) async {
    if (_hotelId == 0) return;
    final newRoom = await _service.create(_hotelId, room);

    // Cập nhật state cache
    state = state.whenData((rooms) => [...rooms, newRoom]);
  }

  /// Cập nhật phòng
  Future<void> updateRoom(int id, Room room) async {
    if (_hotelId == 0) return;
    final updatedRoom = await _service.update(_hotelId, id, room);

    // Cập nhật state cache
    state = state.whenData(
      (rooms) => rooms.map((r) => r.id == id ? updatedRoom : r).toList(),
    );
  }

  /// Xóa phòng
  Future<void> deleteRoom(int id) async {
    if (_hotelId == 0) return;
    await _service.deleteById(_hotelId, id);

    // Cập nhật state cache
    state = state.whenData((rooms) => rooms.where((r) => r.id != id).toList());
  }
}

/// Provider cho danh sách phòng (AsyncNotifierProvider)
final roomsProvider = AsyncNotifierProvider<RoomsNotifier, List<Room>>(() {
  return RoomsNotifier();
});
