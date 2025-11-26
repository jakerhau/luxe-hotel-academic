// ============================================
// LUXE STAFF APP - Rate Plan Service
// REST API wrapper for Rate Plan endpoints
// ============================================

import 'package:ho_su_connect/models/rate_plan.dart';
import 'package:ho_su_connect/services/api_client.dart';
import 'dart:convert';

class RatePlanService {
  final ApiClient _api;

  const RatePlanService(this._api);

  /// GET /hotels/{hotelId}/rate-plans
  Future<List<RatePlan>> getAll(int hotelId) async {
    try {
      final json = await _api.getJson('/hotels/$hotelId/rate-plans');
      final resultList = json['result'] as List?;
      if (resultList == null) return [];
      return resultList
          .map((e) => RatePlan.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      rethrow;
    }
  }

  /// GET /hotels/{hotelId}/rate-plans/{id}
  Future<RatePlan> getById(int hotelId, int id) async {
    try {
      final json = await _api.getJson('/hotels/$hotelId/rate-plans/$id');
      final result = json['result'] as Map<String, dynamic>?;
      if (result == null) throw Exception('Rate plan not found');
      return RatePlan.fromJson(result);
    } catch (e) {
      rethrow;
    }
  }

  /// POST /hotels/{hotelId}/rate-plans
  Future<RatePlan> create(int hotelId, RatePlan rp) async {
    try {
      final body = {
        'code': rp.code,
        'name': rp.name,
        'policyJson': rp.policyJson != null ? jsonEncode(rp.policyJson) : null,
      };
      final json = await _api.postJson('/hotels/$hotelId/rate-plans', body);
      final result = json['result'] as Map<String, dynamic>?;
      if (result == null) throw Exception('Failed to create rate plan');
      final created = RatePlan.fromJson(result);
      return created.copyWith(hotelId: hotelId);
    } catch (e) {
      rethrow;
    }
  }

  /// PUT /hotels/{hotelId}/rate-plans/{id}
  Future<RatePlan> update(int hotelId, int id, RatePlan rp) async {
    try {
      final body = {
        if (rp.code.isNotEmpty) 'code': rp.code,
        if (rp.name.isNotEmpty) 'name': rp.name,
        'policyJson': rp.policyJson != null ? jsonEncode(rp.policyJson) : null,
      };
      final json = await _api.putJson('/hotels/$hotelId/rate-plans/$id', body);
      final result = json['result'] as Map<String, dynamic>?;
      if (result == null) throw Exception('Failed to update rate plan');
      final updated = RatePlan.fromJson(result);
      return updated.copyWith(hotelId: hotelId);
    } catch (e) {
      rethrow;
    }
  }

  /// DELETE /hotels/{hotelId}/rate-plans/{id}
  Future<void> deleteById(int hotelId, int id) async {
    try {
      await _api.delete('/hotels/$hotelId/rate-plans/$id');
    } catch (e) {
      rethrow;
    }
  }
}
