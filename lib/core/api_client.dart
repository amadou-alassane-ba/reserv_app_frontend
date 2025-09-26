import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';

class ApiClient {
  final String baseUrl;

  ApiClient({required this.baseUrl});

  Future<Map<String, dynamic>> signin(String phone, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/local/signin'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'phoneNumber': phone, 'password': password}),
    );
    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> signup(String phone, String password, String role) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/local/signup'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'phoneNumber': phone, 'password': password, 'role': role}),
    );
    return jsonDecode(response.body);
  }
    /// Generic GET method with optional headers
  Future<dynamic> get(String path, {Map<String, String>? headers}) async {
    final response = await http.get(
      Uri.parse('$baseUrl$path'),
      headers: headers,
    );
    
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    } else {
      throw Exception('GET $path failed with status ${response.statusCode}');
    }
  }
  Future<dynamic> post(String path, {Map<String, String>? headers, Object? body}) async {
    final response = await http.post(
      Uri.parse('$baseUrl$path'),
      headers: headers,
      body: jsonEncode(body),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    } else {
      throw Exception('POST $path failed with status ${response.statusCode} → ${response.body}');
    }
  }
  Future<dynamic> patch(String path, {Map<String, String>? headers, Object? body}) async {
  final response = await http.patch(
    Uri.parse('$baseUrl$path'),
    headers: headers,
    body: jsonEncode(body),
  );

  if (response.statusCode >= 200 && response.statusCode < 300) {
    return jsonDecode(response.body);
  } else {
    throw Exception('PATCH $path failed with status ${response.statusCode} → ${response.body}');
  }
}
Future<dynamic> delete(String path, {Map<String, String>? headers}) async {
  final response = await http.delete(
    Uri.parse('$baseUrl$path'),
    headers: headers,
  );

  if (response.statusCode >= 200 && response.statusCode < 300) {
    return jsonDecode(response.body);
  } else {
    throw Exception('DELETE $path failed with status ${response.statusCode} → ${response.body}');
  }
} 


}
