import 'package:flutter/material.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../core/api_client.dart';

class AuthProvider extends ChangeNotifier {
  //final ApiClient apiClient = ApiClient(baseUrl: 'http://localhost:3333');
  final ApiClient apiClient = ApiClient(baseUrl: 'http://192.168.100.161:3333');
  

  String? _token;
  String? _role;
  String? _userId;
  String? _phoneNumber;

  String? get token => _token;
  String? get role => _role;
  String? get userId => _userId;
  String? get phoneNumber => _phoneNumber;

  Future<bool> signin(String phone, String password) async {
    try {
      final res = await apiClient.signin(phone, password);

      if (res.containsKey('access_token')) {
        _setToken(res['access_token']);
        await _registerFcmTokenWithServer(); // register token after login
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> signup(String phone, String password, String role) async {
    try {
      final res = await apiClient.signup(phone, password, role);

      if (res.containsKey('access_token')) {
        _setToken(res['access_token']);
        await _registerFcmTokenWithServer(); // register token after signup
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  void _setToken(String token) {
    _token = token;

    // Decode JWT to extract claims
    final decoded = JwtDecoder.decode(token);

    _role = decoded['role']?.toString();
    _userId = decoded['sub']?.toString();
    _phoneNumber = decoded['phone']?.toString();

    notifyListeners();
  }

  Future<void> _registerFcmTokenWithServer() async {
    try {
      final fcmToken = await FirebaseMessaging.instance.getToken();
      if (fcmToken == null || _token == null) return;

      // send to backend (PATCH /auth/save-fcm-token)
      await apiClient.patch(
        '/auth/save-fcm-token',
        headers: {'Authorization': 'Bearer $_token', 'Content-Type': 'application/json'},
        body: {'token': fcmToken},
      );

      // listen to token refresh and update server
      FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
        if (_token == null) return;
        try {
          await apiClient.patch(
            '/auth/save-fcm-token',
            headers: {'Authorization': 'Bearer $_token', 'Content-Type': 'application/json'},
            body: {'token': newToken},
          );
        } catch (e) {
          debugPrint('Failed to update refreshed token: $e');
        }
      });
    } catch (e) {
      debugPrint('Failed to register FCM token: $e');
    }
  }

  void logout() {
    _token = null;
    _role = null;
    _userId = null;
    _phoneNumber = null;
    notifyListeners();
  }
}
