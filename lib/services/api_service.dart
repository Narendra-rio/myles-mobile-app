import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

typedef JsonMap = Map<String, dynamic>;

class ApiService {
  static String get baseUrl {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000/api';
    }
    return 'http://localhost:3000/api';
  }

  static Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  static JsonMap _decodeResponse(http.Response response) {
    final body = jsonDecode(response.body) as JsonMap;
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    }
    throw Exception(body['message'] ?? 'Terjadi kesalahan pada server.');
  }

  // ==================== AUTH & PROFIL ====================

  static Future<JsonMap> login({
    required String email,
    required String password,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: _headers,
      body: jsonEncode({'email': email, 'password': password}),
    );
    return _decodeResponse(res);
  }

  static Future<JsonMap> register(JsonMap payload) async {
    final res = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: _headers,
      body: jsonEncode(payload),
    );
    return _decodeResponse(res);
  }

  static Future<JsonMap> updateProfile(int userId, JsonMap payload) async {
    final res = await http.put(
      Uri.parse('$baseUrl/auth/profile/$userId'),
      headers: _headers,
      body: jsonEncode(payload),
    );
    return _decodeResponse(res);
  }

  static Future<JsonMap> updatePassword({
    required int userId,
    required String currentPassword,
    required String newPassword,
  }) async {
    final res = await http.put(
      Uri.parse('$baseUrl/auth/password/$userId'),
      headers: _headers,
      body: jsonEncode({
        'current_password': currentPassword,
        'new_password': newPassword,
      }),
    );
    return _decodeResponse(res);
  }

  // ==================== DATA MURID ====================

  static Future<List<dynamic>> getStudents() async {
    final res = await http.get(
      Uri.parse('$baseUrl/students'),
      headers: _headers,
    );
    final body = _decodeResponse(res);
    return body['data'] as List<dynamic>;
  }

  // ==================== JADWAL ====================

  static Future<List<dynamic>> getSchedules({
    required String role,
    required int userId,
  }) async {
    final res = await http.get(
      Uri.parse('$baseUrl/schedules?role=$role&user_id=$userId'),
      headers: _headers,
    );
    final body = _decodeResponse(res);
    return body['data'] as List<dynamic>;
  }

  static Future<void> createSchedule(JsonMap payload) async {
    final res = await http.post(
      Uri.parse('$baseUrl/schedules'),
      headers: _headers,
      body: jsonEncode(payload),
    );
    _decodeResponse(res);
  }

  static Future<void> updateScheduleStatus(int id, String status) async {
    final res = await http.patch(
      Uri.parse('$baseUrl/schedules/$id/status'),
      headers: _headers,
      body: jsonEncode({'status': status}),
    );
    _decodeResponse(res);
  }

  // ==================== MATERI ====================

  static Future<List<dynamic>> getMaterials({
    required String role,
    required int userId,
  }) async {
    final res = await http.get(
      Uri.parse('$baseUrl/materials?role=$role&user_id=$userId'),
      headers: _headers,
    );
    final body = _decodeResponse(res);
    return body['data'] as List<dynamic>;
  }

  static Future<void> createMaterial(JsonMap payload) async {
    final res = await http.post(
      Uri.parse('$baseUrl/materials'),
      headers: _headers,
      body: jsonEncode(payload),
    );
    _decodeResponse(res);
  }

  static Future<void> deleteMaterial(int id) async {
    final res = await http.delete(
      Uri.parse('$baseUrl/materials/$id'),
      headers: _headers,
    );
    _decodeResponse(res);
  }

  // ==================== TUGAS & PENILAIAN ====================

  static Future<List<dynamic>> getAssignments({
    required String role,
    required int userId,
  }) async {
    final res = await http.get(
      Uri.parse('$baseUrl/assignments?role=$role&user_id=$userId'),
      headers: _headers,
    );
    final body = _decodeResponse(res);
    return body['data'] as List<dynamic>;
  }

  static Future<void> createAssignment(JsonMap payload) async {
    final res = await http.post(
      Uri.parse('$baseUrl/assignments'),
      headers: _headers,
      body: jsonEncode(payload),
    );
    _decodeResponse(res);
  }

  static Future<void> submitAssignment(int id, JsonMap payload) async {
    final res = await http.put(
      Uri.parse('$baseUrl/assignments/$id/submit'),
      headers: _headers,
      body: jsonEncode(payload),
    );
    _decodeResponse(res);
  }

  static Future<void> gradeAssignment(int id, JsonMap payload) async {
    final res = await http.put(
      Uri.parse('$baseUrl/assignments/$id/grade'),
      headers: _headers,
      body: jsonEncode(payload),
    );
    _decodeResponse(res);
  }

  static Future<void> deleteAssignment(int id) async {
    final res = await http.delete(
      Uri.parse('$baseUrl/assignments/$id'),
      headers: _headers,
    );
    _decodeResponse(res);
  }
}