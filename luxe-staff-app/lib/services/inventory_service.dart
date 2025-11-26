import 'package:ho_su_connect/models/inventory.dart';
import 'package:ho_su_connect/services/api_client.dart';

class InventoryService {
  final ApiClient _apiClient = ApiClient();

  // GET /hotels/{hotelId}/inventory
  Future<List<Inventory>> getAllInventory(int hotelId) async {
    final response = await _apiClient.getJson('/hotels/$hotelId/inventory');
    final List<dynamic> data = response['result'] as List<dynamic>;
    return data.map((json) => Inventory.fromJson(json)).toList();
  }

  // GET /hotels/{hotelId}/inventory/{inventoryId}
  Future<Inventory> getInventoryById(int hotelId, int inventoryId) async {
    final response = await _apiClient.getJson(
      '/hotels/$hotelId/inventory/$inventoryId',
    );
    return Inventory.fromJson(response['result']);
  }

  // GET /hotels/{hotelId}/inventory/room-types/{roomTypeId}
  Future<List<Inventory>> getInventoryByRoomType(
    int hotelId,
    int roomTypeId,
  ) async {
    final response = await _apiClient.getJson(
      '/hotels/$hotelId/inventory/room-types/$roomTypeId',
    );
    final List<dynamic> data = response['result'] as List<dynamic>;
    return data.map((json) => Inventory.fromJson(json)).toList();
  }

  // GET /hotels/{hotelId}/inventory/room-types/{roomTypeId}/date/{date}
  Future<Inventory> getInventoryByRoomTypeAndDate(
    int hotelId,
    int roomTypeId,
    String date,
  ) async {
    final response = await _apiClient.getJson(
      '/hotels/$hotelId/inventory/room-types/$roomTypeId/date/$date',
    );
    return Inventory.fromJson(response['result']);
  }

  // GET /hotels/{hotelId}/inventory/room-types/{roomTypeId}/date-range
  Future<List<Inventory>> getInventoryByDateRange(
    int hotelId,
    int roomTypeId,
    String startDate,
    String endDate,
  ) async {
    final response = await _apiClient.getJson(
      '/hotels/$hotelId/inventory/room-types/$roomTypeId/date-range?startDate=$startDate&endDate=$endDate',
    );
    final List<dynamic> data = response['result'] as List<dynamic>;
    return data.map((json) => Inventory.fromJson(json)).toList();
  }

  // GET /hotels/{hotelId}/inventory/exists/room-types/{roomTypeId}/date/{date}
  Future<bool> checkInventoryExists(
    int hotelId,
    int roomTypeId,
    String date,
  ) async {
    final response = await _apiClient.getJson(
      '/hotels/$hotelId/inventory/exists/room-types/$roomTypeId/date/$date',
    );
    return response['message'] == 'true';
  }

  // POST /hotels/{hotelId}/inventory
  Future<Inventory> createInventory(int hotelId, Inventory inventory) async {
    final response = await _apiClient.postJson('/hotels/$hotelId/inventory', {
      'roomTypeId': inventory.roomTypeId,
      'date': inventory.date.toIso8601String().split('T')[0],
      'allotment': inventory.allotment,
    });
    return Inventory.fromJson(response['result']);
  }

  // PUT /hotels/{hotelId}/inventory/{inventoryId}
  Future<Inventory> updateInventory(
    int hotelId,
    int inventoryId,
    Inventory inventory,
  ) async {
    final response = await _apiClient
        .putJson('/hotels/$hotelId/inventory/$inventoryId', {
          'date': inventory.date.toIso8601String().split('T')[0],
          'allotment': inventory.allotment,
        });
    return Inventory.fromJson(response['result']);
  }

  // DELETE /hotels/{hotelId}/inventory/{inventoryId}
  Future<void> deleteInventory(int hotelId, int inventoryId) async {
    await _apiClient.delete('/hotels/$hotelId/inventory/$inventoryId');
  }

  // DELETE /hotels/{hotelId}/inventory/room-types/{roomTypeId}/date/{date}
  Future<void> deleteInventoryByDate(
    int hotelId,
    int roomTypeId,
    String date,
  ) async {
    await _apiClient.delete(
      '/hotels/$hotelId/inventory/room-types/$roomTypeId/date/$date',
    );
  }
}
