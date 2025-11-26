import '../models/hotel.dart';
import 'api_client.dart';

class HotelService {
  final ApiClient _api;
  HotelService(this._api);

  Future<List<Hotel>> getAll() async {
    final json = await _api.getJson('/hotels');
    final List data = (json['result'] as List?) ?? [];
    return data.map((e) => Hotel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Hotel> getById(int id) async {
    final json = await _api.getJson('/hotels/$id');
    return Hotel.fromJson(json['result'] as Map<String, dynamic>);
  }

  Future<Hotel> create(Hotel payload) async {
    final json = await _api.postJson('/hotels', payload.toJson());
    return Hotel.fromJson(json['result'] as Map<String, dynamic>);
  }

  Future<Hotel> update(int id, Hotel payload) async {
    final json = await _api.putJson('/hotels/$id', payload.toJson());
    return Hotel.fromJson(json['result'] as Map<String, dynamic>);
  }

  Future<void> deleteById(int id) async {
    await _api.delete('/hotels/$id');
  }
}
