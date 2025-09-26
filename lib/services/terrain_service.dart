import 'package:flutter/foundation.dart';
import '../core/api_client.dart';
import '../models/terrain.dart';

class TerrainService {
  //final ApiClient apiClient = ApiClient(baseUrl: 'http://localhost:3333');
  final ApiClient apiClient = ApiClient(baseUrl: 'http://192.168.100.161:3333');

  /// Fetch terrains of the currently authenticated owner
  Future<List<Terrain>> getMyTerrains(String token) async {
    try {
      final res = await apiClient.get(
        '/terrains/owner/me',
        headers: {'Authorization': 'Bearer $token'},
      );

      if (res is List) {
        return res.map((e) => Terrain.fromJson(e as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (e) {
      if (kDebugMode) print('Error fetching my terrains: $e');
      return [];
    }
  }

  /// Fetch all terrains (for admin/player)
  Future<List<Terrain>> getAllTerrains({
    int skip = 0,
    int take = 20,
    required String token,
  }) async {
    try {
      final res = await apiClient.get(
        '/terrains?skip=$skip&take=$take',
        headers: {'Authorization': 'Bearer $token'},
      );

      if (res is List) {
        return res.map((e) => Terrain.fromJson(e as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (e) {
      if (kDebugMode) print('Error fetching all terrains: $e');
      return [];
    }
  }

  /// Create a terrain (only for owner)
  Future<Terrain?> createTerrain({
    required String token,
    required String name,
    required String address,
    required double pricePerHour,
  }) async {
    try {
      final res = await apiClient.post(
        '/terrains',
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: {
          'name': name,
          'address': address,
          'pricePerHour': pricePerHour,
        },
      );

      return Terrain.fromJson(res as Map<String, dynamic>);
    } catch (e) {
      if (kDebugMode) print('Error creating terrain: $e');
      return null;
    }
  }

  Future<Terrain?> updateTerrain({
  required int id,
  required String token,
  String? name,
  String? address,
  double? pricePerHour,
}) async {
  try {
    final body = <String, dynamic>{};
    if (name != null) body['name'] = name;
    if (address != null) body['address'] = address;
    if (pricePerHour != null) body['pricePerHour'] = pricePerHour;

    final res = await apiClient.patch(
      '/terrains/$id',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: body,
    );

    return Terrain.fromJson(res as Map<String, dynamic>);
  } catch (e) {
    if (kDebugMode) print('Error updating terrain: $e');
    return null;
  }
}
/// Delete a terrain
Future<bool> deleteTerrain(int terrainId, String token) async {
  try {
    final res = await apiClient.delete(
      '/terrains/$terrainId',
      headers: {'Authorization': 'Bearer $token'},
    );
    return true;
  } catch (e) {
    if (kDebugMode) print('Error deleting terrain: $e');
    return false;
  }
}


}
