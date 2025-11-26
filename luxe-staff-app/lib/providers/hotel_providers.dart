import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/hotel.dart';
import '../services/api_client.dart';
import '../services/hotel_service.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient();
});

final hotelServiceProvider = Provider<HotelService>((ref) {
  final api = ref.watch(apiClientProvider);
  return HotelService(api);
});

class HotelsNotifier extends AsyncNotifier<List<Hotel>> {
  @override
  Future<List<Hotel>> build() async {
    final service = ref.read(hotelServiceProvider);
    return service.getAll();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final service = ref.read(hotelServiceProvider);
      return service.getAll();
    });
  }

  Future<void> addHotel(Hotel hotel) async {
    final service = ref.read(hotelServiceProvider);
    final created = await service.create(hotel);
    final current = state.value ?? [];
    state = AsyncData([...current, created]);
  }

  Future<void> updateHotel(Hotel hotel) async {
    final service = ref.read(hotelServiceProvider);
    final updated = await service.update(hotel.id, hotel);
    final current = state.value ?? [];
    final next = current.map((h) => h.id == updated.id ? updated : h).toList();
    state = AsyncData(next);
  }

  Future<void> deleteHotel(int id) async {
    final service = ref.read(hotelServiceProvider);
    await service.deleteById(id);
    final current = state.value ?? [];
    state = AsyncData(current.where((h) => h.id != id).toList());
  }
}

final hotelsProvider = AsyncNotifierProvider<HotelsNotifier, List<Hotel>>(
  HotelsNotifier.new,
);
