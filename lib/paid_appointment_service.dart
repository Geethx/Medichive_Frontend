import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class PaidAppointmentService {
  static const String baseUrl = 'http://localhost:3000'; // For emulator

  // Get all paid appointments for the logged-in doctor
  static Future<List<dynamic>> getDoctorPaidAppointments() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) {
        throw Exception('Authentication token not found. Please login again.');
      }

      print('Fetching paid appointments for authenticated doctor...');
      final response = await http.get(
        Uri.parse('$baseUrl/paid-appointment/my'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      print('Response status: ${response.statusCode}');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        print('Found ${data.length} paid appointments for this doctor');
        return data;
      } else if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      } else {
        throw Exception(
          'Failed to load paid appointments: ${response.statusCode}',
        );
      }
    } catch (e) {
      print('Error fetching paid appointments: $e');
      if (e.toString().contains('SocketException') ||
          e.toString().contains('Connection')) {
        throw Exception(
          'Network error. Please check your internet connection and ensure the server is running.',
        );
      }
      rethrow;
    }
  }

  // Get finished paid appointments for the logged-in doctor (for medical data entry)
  static Future<List<dynamic>> getDoctorFinishedAppointments() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) {
        throw Exception('Authentication token not found. Please login again.');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/paid-appointment/my/finished'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data;
      } else if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      } else {
        throw Exception(
          'Failed to load finished appointments: ${response.statusCode}',
        );
      }
    } catch (e) {
      if (e.toString().contains('SocketException') ||
          e.toString().contains('Connection')) {
        throw Exception(
          'Network error. Please check your internet connection and ensure the server is running.',
        );
      }
      rethrow;
    }
  }

  // Get paid appointments for a specific doctor
  static Future<List<dynamic>> getPaidAppointmentsForDoctor(
    String doctorId,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) {
        throw Exception('Authentication token not found. Please login again.');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/paid-appointment/doctor/$doctorId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data;
      } else if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      } else if (response.statusCode == 404) {
        throw Exception('Doctor not found or no paid appointments available.');
      } else {
        throw Exception(
          'Failed to load paid appointments: ${response.statusCode}',
        );
      }
    } catch (e) {
      if (e.toString().contains('SocketException') ||
          e.toString().contains('Connection')) {
        throw Exception(
          'Network error. Please check your internet connection and ensure the server is running.',
        );
      }
      rethrow;
    }
  }

  // Mark paid appointment as finished
  static Future<void> markAsFinished(String appointmentId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) {
        throw Exception('Authentication token not found. Please login again.');
      }

      final response = await http.patch(
        Uri.parse('$baseUrl/paid-appointment/$appointmentId/finish'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode != 200) {
        throw Exception(
          'Failed to mark appointment as finished: ${response.statusCode}',
        );
      }
    } catch (e) {
      if (e.toString().contains('SocketException') ||
          e.toString().contains('Connection')) {
        throw Exception('Network error. Please check your connection.');
      }
      rethrow;
    }
  }

  // Mark paid appointment as in progress
  static Future<void> markAsInProgress(String appointmentId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) {
        throw Exception('Authentication token not found. Please login again.');
      }

      final response = await http.patch(
        Uri.parse('$baseUrl/paid-appointment/$appointmentId/in-progress'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode != 200) {
        throw Exception(
          'Failed to mark appointment as in progress: ${response.statusCode}',
        );
      }
    } catch (e) {
      if (e.toString().contains('SocketException') ||
          e.toString().contains('Connection')) {
        throw Exception('Network error. Please check your connection.');
      }
      rethrow;
    }
  }

  // Cancel paid appointment
  static Future<void> cancelAppointment(String appointmentId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) {
        throw Exception('Authentication token not found. Please login again.');
      }

      final response = await http.patch(
        Uri.parse('$baseUrl/paid-appointment/$appointmentId/cancel'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to cancel appointment: ${response.statusCode}');
      }
    } catch (e) {
      if (e.toString().contains('SocketException') ||
          e.toString().contains('Connection')) {
        throw Exception('Network error. Please check your connection.');
      }
      rethrow;
    }
  }

  // Get patient details (reuse from appointment service structure)
  static Future<Map<String, dynamic>> getPatientDetails(
    String patientId,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      final response = await http.get(
        Uri.parse('$baseUrl/patient/$patientId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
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

  // Create a new paid appointment
  static Future<Map<String, dynamic>> createPaidAppointment({
    required String patientId,
    required String doctorId,
    required DateTime appointmentDate,
    required String appointmentTime,
    required String reason,
    required double amount,
    required String paymentMethod,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) {
        throw Exception('Authentication token not found. Please login again.');
      }

      final response = await http.post(
        Uri.parse('$baseUrl/paid-appointment'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'patientId': patientId,
          'doctorId': doctorId,
          'appointmentDate': appointmentDate.toIso8601String(),
          'appointmentTime': appointmentTime,
          'reason': reason,
          'amount': amount,
          'paymentMethod': paymentMethod,
        }),
      );

      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'Failed to create paid appointment: ${response.statusCode}',
        );
      }
    } catch (e) {
      if (e.toString().contains('SocketException') ||
          e.toString().contains('Connection')) {
        throw Exception('Network error. Please check your connection.');
      }
      rethrow;
    }
  }

  // Mark appointment as finished (for testing purposes)
  static Future<Map<String, dynamic>> markAppointmentAsFinished(
    String appointmentId,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null) {
        throw Exception('Authentication token not found. Please login again.');
      }

      final response = await http.patch(
        Uri.parse('$baseUrl/paid-appointment/$appointmentId/finish'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception(
          'Failed to mark appointment as finished: ${response.statusCode}',
        );
      }
    } catch (e) {
      if (e.toString().contains('SocketException') ||
          e.toString().contains('Connection')) {
        throw Exception('Network error. Please check your connection.');
      }
      rethrow;
    }
  }
}
