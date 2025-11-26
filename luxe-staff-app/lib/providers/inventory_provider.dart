// ============================================
// LUXE STAFF APP - Inventory Provider
// ============================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/inventory.dart';
import '../services/inventory_service.dart';

/// Provider for Inventory Service
final inventoryServiceProvider = Provider<InventoryService>((ref) {
  return InventoryService();
});

/// Notifier for managing inventory state
class InventoryNotifier extends StateNotifier<AsyncValue<List<Inventory>>> {
  final InventoryService _service;
  int? _currentHotelId;
  int? _currentRoomTypeId;
  DateTime? _startDate;
  DateTime? _endDate;

  InventoryNotifier(this._service) : super(const AsyncValue.loading());

  /// Initialize with hotel ID
  Future<void> initialize(int hotelId) async {
    _currentHotelId = hotelId;
    await refresh();
  }

  /// Set hotel ID and reload
  Future<void> setHotelId(int hotelId) async {
    if (_currentHotelId == hotelId) return;
    _currentHotelId = hotelId;
    await refresh();
  }

  /// Filter by room type
  Future<void> filterByRoomType(int? roomTypeId) async {
    _currentRoomTypeId = roomTypeId;
    await refresh();
  }

  /// Filter by date range
  Future<void> filterByDateRange(DateTime? start, DateTime? end) async {
    _startDate = start;
    _endDate = end;
    await refresh();
  }

  /// Refresh inventory list
  Future<void> refresh() async {
    if (_currentHotelId == null) {
      state = const AsyncValue.data([]);
      return;
    }

    state = const AsyncValue.loading();

    try {
      List<Inventory> inventories;

      // If room type and date range are specified, use date range query
      if (_currentRoomTypeId != null &&
          _startDate != null &&
          _endDate != null) {
        inventories = await _service.getInventoryByDateRange(
          _currentHotelId!,
          _currentRoomTypeId!,
          _formatDate(_startDate!),
          _formatDate(_endDate!),
        );
      }
      // If only room type is specified
      else if (_currentRoomTypeId != null) {
        inventories = await _service.getInventoryByRoomType(
          _currentHotelId!,
          _currentRoomTypeId!,
        );
      }
      // Otherwise get all inventory for hotel
      else {
        inventories = await _service.getAllInventory(_currentHotelId!);
      }

      // Apply date filter if dates are set but no room type
      if (_startDate != null &&
          _endDate != null &&
          _currentRoomTypeId == null) {
        inventories = inventories.where((inv) {
          return inv.date.isAfter(
                _startDate!.subtract(const Duration(days: 1)),
              ) &&
              inv.date.isBefore(_endDate!.add(const Duration(days: 1)));
        }).toList();
      }

      state = AsyncValue.data(inventories);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  /// Add new inventory
  Future<void> addInventory(Inventory inventory) async {
    if (_currentHotelId == null) return;

    try {
      await _service.createInventory(_currentHotelId!, inventory);
      await refresh();
    } catch (e) {
      rethrow;
    }
  }

  /// Update inventory
  Future<void> updateInventory(Inventory inventory) async {
    if (_currentHotelId == null) return;

    try {
      await _service.updateInventory(_currentHotelId!, inventory.id, inventory);
      await refresh();
    } catch (e) {
      rethrow;
    }
  }

  /// Delete inventory
  Future<void> deleteInventory(int inventoryId) async {
    if (_currentHotelId == null) return;

    try {
      await _service.deleteInventory(_currentHotelId!, inventoryId);
      await refresh();
    } catch (e) {
      rethrow;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}

/// Provider for inventory state
final inventoryProvider =
    StateNotifierProvider<InventoryNotifier, AsyncValue<List<Inventory>>>((
      ref,
    ) {
      final service = ref.watch(inventoryServiceProvider);
      return InventoryNotifier(service);
    });
