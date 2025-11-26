import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ho_su_connect/models/inventory.dart';
import 'package:ho_su_connect/services/inventory_service.dart';

final inventoryServiceProvider = Provider<InventoryService>((ref) {
  return InventoryService();
});

class InventoriesNotifier extends AsyncNotifier<List<Inventory>> {
  final InventoryService _service = InventoryService();
  int? _currentHotelId;

  @override
  Future<List<Inventory>> build() async {
    return [];
  }

  Future<void> setHotelId(int hotelId) async {
    _currentHotelId = hotelId;
    state = const AsyncLoading();
    try {
      final inventories = await _service.getAllInventory(hotelId);
      state = AsyncData(inventories);
    } catch (e, stack) {
      state = AsyncError(e, stack);
    }
  }

  Future<void> initialize(int hotelId) async {
    await setHotelId(hotelId);
  }

  Future<void> refresh() async {
    if (_currentHotelId != null) {
      await setHotelId(_currentHotelId!);
    }
  }

  Future<void> addInventory(Inventory inventory) async {
    if (_currentHotelId == null) return;

    try {
      final newInventory = await _service.createInventory(
        _currentHotelId!,
        inventory,
      );

      state.whenData((inventories) {
        state = AsyncData([...inventories, newInventory]);
      });
    } catch (e, stack) {
      state = AsyncError(e, stack);
      rethrow;
    }
  }

  Future<void> updateInventory(int inventoryId, Inventory inventory) async {
    if (_currentHotelId == null) return;

    try {
      final updatedInventory = await _service.updateInventory(
        _currentHotelId!,
        inventoryId,
        inventory,
      );

      state.whenData((inventories) {
        final index = inventories.indexWhere((inv) => inv.id == inventoryId);
        if (index != -1) {
          final updated = [...inventories];
          updated[index] = updatedInventory;
          state = AsyncData(updated);
        }
      });
    } catch (e, stack) {
      state = AsyncError(e, stack);
      rethrow;
    }
  }

  Future<void> deleteInventory(int inventoryId) async {
    if (_currentHotelId == null) return;

    try {
      await _service.deleteInventory(_currentHotelId!, inventoryId);

      state.whenData((inventories) {
        state = AsyncData(
          inventories.where((inv) => inv.id != inventoryId).toList(),
        );
      });
    } catch (e, stack) {
      state = AsyncError(e, stack);
      rethrow;
    }
  }
}

final inventoriesProvider =
    AsyncNotifierProvider<InventoriesNotifier, List<Inventory>>(() {
      return InventoriesNotifier();
    });
