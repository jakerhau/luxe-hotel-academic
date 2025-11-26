// ============================================
// HO_SU_CONNECT - Room Service (REST API Wrapper)
// ============================================

import 'package:ho_su_connect/models/room.dart';
import 'package:ho_su_connect/services/api_client.dart';

/// Service quản lý phòng thông qua REST API
class RoomService {
  final ApiClient _api;

  const RoomService(this._api);

  /// Lấy tất cả phòng của khách sạn
  /// GET /hotels/{hotelId}/rooms
  Future<List<Room>> getAll(int hotelId) async {
    final response = await _api.getJson('/hotels/$hotelId/rooms');
    final result = response['result'] as List? ?? [];
    return result
        .map((json) => Room.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Lấy phòng theo ID
  /// GET /hotels/{hotelId}/rooms/{id}
  Future<Room> getById(int hotelId, int id) async {
    final response = await _api.getJson('/hotels/$hotelId/rooms/$id');
    return Room.fromJson(response['result'] as Map<String, dynamic>);
  }

  /// Lấy danh sách phòng trống
  /// GET /hotels/{hotelId}/rooms/available
  Future<List<Room>> getAvailable(int hotelId) async {
    final response = await _api.getJson('/hotels/$hotelId/rooms/available');
    final result = response['result'] as List? ?? [];
    return result
        .map((json) => Room.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Tạo phòng mới
  /// POST /hotels/{hotelId}/rooms
  Future<Room> create(int hotelId, Room room) async {
    final response = await _api.postJson(
      '/hotels/$hotelId/rooms',
      room.toJson(),
    );
    return Room.fromJson(response['result'] as Map<String, dynamic>);
  }

  /// Cập nhật thông tin phòng
  /// PUT /hotels/{hotelId}/rooms/{id}
  Future<Room> update(int hotelId, int id, Room room) async {
    final response = await _api.putJson(
      '/hotels/$hotelId/rooms/$id',
      room.toJson(),
    );
    return Room.fromJson(response['result'] as Map<String, dynamic>);
  }

  /// Xóa phòng
  /// DELETE /hotels/{hotelId}/rooms/{id}
  Future<void> deleteById(int hotelId, int id) async {
    await _api.delete('/hotels/$hotelId/rooms/$id');
  }
}
