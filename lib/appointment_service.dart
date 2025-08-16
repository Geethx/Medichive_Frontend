import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AppointmentService {
  static const String baseUrl = 'http://localhost:3000'; // For emulator

  static Future<List<dynamic>> getDoctorAppointments() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final response = await http.get(
      Uri.parse('$baseUrl/appointment/my'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load appointments');
    }
  }

  // If you have a /appointment/my/paid endpoint, update this as well
  static Future<List<dynamic>> getPaidAppointments() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final response = await http.get(
      Uri.parse('$baseUrl/appointment/my/paid'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load paid appointments');
    }
  }

  static Future<List<dynamic>> getAppointmentsForDoctor(String doctorId) async {
    try {
      print('Fetching appointments for doctorId: $doctorId');

      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) {
        print('No auth token found');
        throw Exception('Authentication token not found. Please login again.');
      }

      print('Using token: ${token.substring(0, 20)}...');
      print('Calling URL: $baseUrl/appointment/doctor/$doctorId');

      final response = await http.get(
        Uri.parse('$baseUrl/appointment/doctor/$doctorId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        print('Successfully fetched ${data.length} appointments');
        return data;
      } else if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      } else if (response.statusCode == 404) {
        throw Exception('Doctor not found or no appointments available.');
      } else {
        throw Exception(
          'Server error: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      print('Error fetching appointments: $e');
      if (e.toString().contains('SocketException') ||
          e.toString().contains('Connection')) {
        throw Exception(
          'Network error. Please check your internet connection and ensure the server is running.',
        );
      }
      rethrow;
    }
  }

  static Future<void> acceptAppointment(String appointmentId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final response = await http.patch(
      Uri.parse('$baseUrl/appointment/$appointmentId/accept'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to accept appointment');
    }
  }

  static Future<void> rejectAppointment(String appointmentId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final response = await http.patch(
      Uri.parse('$baseUrl/appointment/$appointmentId/reject'),
      headers: {'Authorization': 'Bearer $token'},
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to reject appointment');
    }
  }

  // Get patient details
  static Future<Map<String, dynamic>> getPatientDetails(
    String patientId,
  ) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/patient/$patientId'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception(
          'Failed to get patient details: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('Error fetching patient details: $e');
    }
  }
}
