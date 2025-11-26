// ============================================
// LUXE STAFF APP - Room Type Service
// REST API wrapper for Room Type endpoints
// ============================================

import 'package:ho_su_connect/models/room_type.dart';
import 'package:ho_su_connect/services/api_client.dart';

class RoomTypeService {
  final ApiClient _api;

  const RoomTypeService(this._api);

  /// Get all room types for a hotel
  /// GET /hotels/{hotelId}/room-types
  Future<List<RoomType>> getAll(int hotelId) async {
    try {
      final json = await _api.getJson('/hotels/$hotelId/room-types');
      final resultList = json['result'] as List?;
      if (resultList == null) return [];
      return resultList
          .map((e) => RoomType.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  /// Get single room type by ID
  /// GET /hotels/{hotelId}/room-types/{id}
  Future<RoomType> getById(int hotelId, int id) async {
    try {
      final json = await _api.getJson('/hotels/$hotelId/room-types/$id');
      final result = json['result'] as Map<String, dynamic>?;
      if (result == null) throw Exception('Room type not found');
      return RoomType.fromJson(result);
    } catch (e) {
      rethrow;
    }
  }

  /// Create new room type
  /// POST /hotels/{hotelId}/room-types
  Future<RoomType> create(int hotelId, RoomType roomType) async {
    try {
      final body = {
        'name': roomType.name,
        'description': roomType.description,
        'amenities': roomType.amenities,
        'maxOccupancy': roomType.capacity,
        'coverImage': roomType.coverImage,
        'galleryImages': roomType.galleryImages,
      };
      final json = await _api.postJson('/hotels/$hotelId/room-types', body);
      final result = json['result'] as Map<String, dynamic>?;
      if (result == null) throw Exception('Failed to create room type');
      final created = RoomType.fromJson(result);
      return created.copyWith(hotelId: hotelId);
    } catch (e) {
      rethrow;
    }
  }

  /// Update existing room type
  /// PUT /hotels/{hotelId}/room-types/{id}
  Future<RoomType> update(int hotelId, int id, RoomType roomType) async {
    try {
      final body = {
        if (roomType.name.isNotEmpty) 'name': roomType.name,
        if (roomType.description != null && roomType.description!.isNotEmpty)
          'description': roomType.description,
        if (roomType.amenities != null) 'amenities': roomType.amenities,
        'maxOccupancy': roomType.capacity,
        if (roomType.coverImage != null && roomType.coverImage!.isNotEmpty)
          'coverImage': roomType.coverImage,
        if (roomType.galleryImages != null &&
            roomType.galleryImages!.isNotEmpty)
          'galleryImages': roomType.galleryImages,
      };
      final json = await _api.putJson('/hotels/$hotelId/room-types/$id', body);
      final result = json['result'] as Map<String, dynamic>?;
      if (result == null) throw Exception('Failed to update room type');
      final updated = RoomType.fromJson(result);
      return updated.copyWith(hotelId: hotelId);
    } catch (e) {
      rethrow;
    }
  }

  /// Delete room type
  /// DELETE /hotels/{hotelId}/room-types/{id}
  Future<void> deleteById(int hotelId, int id) async {
    try {
      await _api.delete('/hotels/$hotelId/room-types/$id');
    } catch (e) {
      rethrow;
    }
  }
}
