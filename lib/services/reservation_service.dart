import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:reserv_app/core/api_client.dart';
import 'package:reserv_app/models/reservation.dart';
import 'package:reserv_app/services/notification_service.dart';

class ReservationService {
  //final String baseUrl = "http://localhost:3333";
  final String baseUrl = "http://192.168.100.161:3333";
  final NotificationService _notificationService = NotificationService();

  /// Fetch all reservations for a terrain
  Future<List<DateTime>> getReservationsForTerrain(int terrainId, String token) async {
    final url = Uri.parse('$baseUrl/reservations/terrain/$terrainId');

    final res = await http.get(url, headers: {
      "Authorization": "Bearer $token",
      "Content-Type": "application/json",
    });

    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body);
      return data.map<DateTime>((item) => DateTime.parse(item['startTime'])).toList();
    } else {
      print("Failed to fetch reservations: ${res.statusCode} ${res.body}");
      throw Exception("Failed to fetch reservations");
    }
  }


Future<List<Reservation>> getPlayerReservations(String token) async {
    final res = await http.get(
      Uri.parse('$baseUrl/reservations'), // fixed
      headers: {'Authorization': 'Bearer $token'},
    );

    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body);
      return data.map((e) => Reservation.fromJson(e)).toList();
    }
    throw Exception('Failed to load reservations');
  }

  Future<List<Reservation>> getOwnerReservations(String token) async {
    final res = await http.get(
      Uri.parse('$baseUrl/reservations/owner/mine'), // fixed
      headers: {'Authorization': 'Bearer $token'},
    );

    if (res.statusCode == 200) {
      final List data = jsonDecode(res.body);
      return data.map((e) => Reservation.fromJson(e)).toList();
    }
    throw Exception('Failed to load owner reservations');
  }

  /// Check if a specific time slot is available
  Future<bool> checkAvailability({
    required int terrainId,
    required DateTime start,
    required DateTime end,
    required String token,
  }) async {
    final url = Uri.parse(
      '$baseUrl/terrains/$terrainId/availability?start=${start.toIso8601String()}&end=${end.toIso8601String()}',
    );

    final res = await http.get(url, headers: {
      "Authorization": "Bearer $token",
      "Content-Type": "application/json",
    });

    if (res.statusCode == 200) {
      final data = jsonDecode(res.body);
      return data['available'] as bool;
    } else {
      print("Availability check failed: ${res.statusCode} ${res.body}");
      throw Exception("Availability check failed");
    }
  }



  Future<bool> createReservation({
  required String token,
  required int terrainId,
  required int userId,
  required DateTime startTime,
  required DateTime endTime,
  required String locale, // pass app locale
}) async {
  final res = await http.post(
    Uri.parse('$baseUrl/reservations'),
    headers: {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    },
    body: jsonEncode({
      'terrainId': terrainId,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
    }),
  );

  if (res.statusCode == 201) {
    // Fetch terrain details to show in notification
    final terrain = await getTerrainById(token, terrainId);

    // 🔹 Notify owner immediately
  await _notificationService.showNotification(
  title: locale.startsWith('fr') ? 'Nouvelle réservation' : 'New Reservation',
  body: locale.startsWith('fr')
      ? 'Un joueur a réservé votre terrain "${terrain['name']}"'
      : 'A player reserved your "${terrain['name']}" field',
);

    return true;
  }

  if (res.statusCode == 400) {
    final body = jsonDecode(res.body);
    throw Exception(body['message'] ?? 'Slot unavailable');
  }

  return false;
}

Future<void> updateReservationStatus({
  required String token,
  required int reservationId,
  required String status,
  required String locale, // app locale
  required String playerName, // optional for personalization
  required String terrainName,
}) async {
  final response = await http.patch(
    Uri.parse('$baseUrl/reservations/$reservationId/status'),
    headers: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    },
    body: jsonEncode({'status': status}),
  );

  if (response.statusCode != 200) {
    throw Exception('Failed to update reservation status');
  }

  // 🔹 Notify player immediately
 await _notificationService.showNotification(
  title: locale.startsWith('fr') ? 'Mise à jour de réservation' : 'Reservation Update',
  body: locale.startsWith('fr')
      ? 'Votre réservation pour "$terrainName" est maintenant "$status"'
      : 'Your reservation for "$terrainName" is now "$status"',
);

}

Future<Map<String, dynamic>> getTerrainById(String token, int terrainId) async {
  final res = await http.get(
    Uri.parse('$baseUrl/terrains/$terrainId'),
    headers: {'Authorization': 'Bearer $token'},
  );

  if (res.statusCode == 200) {
    final data = jsonDecode(res.body);
    // Return both name and ownerId
    return {
      'name': data['name'] ?? 'Unknown terrain',
      'ownerId': data['ownerId'],
    };
  } else {
    throw Exception("Failed to load terrain");
  }
}


  Future<Map<String, dynamic>?> getUserById(int id, String token) async {
    final ApiClient apiClient = ApiClient(baseUrl: 'http://192.168.100.161:3333');
    try {
      final res = await apiClient.get(
        '/auth/user/$id',
        headers: {
          'Authorization': 'Bearer $token',
        },
      );
      return res;
    } catch (e) {
      print('Error fetching user by id: $e');
      return null;
    }
  }

}


