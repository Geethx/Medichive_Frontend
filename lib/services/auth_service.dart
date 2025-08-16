import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/doctor.dart';
import '../models/auth_response.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class AuthService {
  final String baseUrl = kIsWeb ? 'http://localhost:3000' : 'http://10.0.2.2:3000';
  static const String tokenKey = 'auth_token';
  static const String doctorKey = 'doctor_data';
  static const String refreshTokenKey = 'refresh_token';

  Future<http.Response> login(String email, String password) async {
    final url = Uri.parse('$baseUrl/auth/login');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    return response;
  }

  Future<Doctor> register({
    required String email,
    required String password,
    required String name,
    String? specialization,
    String? contactNumber,
    String? nic,
    String? gender,
    List<String>? availableTimeSlots,
  }) async {
    try {
      final Map<String, dynamic> body = {
        'email': email,
        'password': password,
        'name': name,
      };
      if (specialization != null && specialization.isNotEmpty) body['specialization'] = specialization;
      if (contactNumber != null && contactNumber.isNotEmpty) body['contactNumber'] = contactNumber;
      if (nic != null && nic.isNotEmpty) body['nic'] = nic;
      if (gender != null && gender.isNotEmpty) body['gender'] = gender;
      if (availableTimeSlots != null && availableTimeSlots.isNotEmpty) body['availableTimeSlots'] = availableTimeSlots;

      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(body),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return Doctor.fromJson(json.decode(response.body));
      } else {
        final errorData = json.decode(response.body);
        throw Exception(errorData['message'] ?? 'Registration failed');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<void> registerDoctor(Map<String, dynamic> doctorData) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register-doctor'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(doctorData),
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      final errorData = json.decode(response.body);
      throw Exception(errorData['message'] ?? 'Doctor registration failed');
    }
  }

  Future<void> saveAuthData(AuthResponse authResponse) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(tokenKey, authResponse.accessToken);
    await prefs.setString(refreshTokenKey, authResponse.refreshToken ?? '');
    await prefs.setString(doctorKey, json.encode(authResponse.doctor.toJson()));
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(tokenKey);
  }

  Future<String?> getRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(refreshTokenKey);
  }

  Future<Doctor?> getCurrentDoctor() async {
    final prefs = await SharedPreferences.getInstance();
    final doctorJson = prefs.getString(doctorKey);
    if (doctorJson != null) {
      try {
        return Doctor.fromJson(json.decode(doctorJson));
      } catch (e) {
        await prefs.remove(doctorKey);
        return null;
      }
    }
    return null;
  }

  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(tokenKey);
    await prefs.remove(refreshTokenKey);
    await prefs.remove(doctorKey);
  }

  Future<http.Response> refreshToken(String refreshToken) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/refresh'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'refreshToken': refreshToken}),
    );
    return response;
  }
}