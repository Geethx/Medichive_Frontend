import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' show kIsWeb;

class DoctorTimeSlotsService {
  static final String baseUrl = kIsWeb ? 'http://localhost:3000' : 'http://10.0.2.2:3000';

  // Fetch time slots for a specific doctor by doctorId
  static Future<Map<String, dynamic>> getDoctorTimeSlots(String doctorId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/doctor/$doctorId/time-slots'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to load time slots: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching time slots: $e');
    }
  }

  // Fetch all doctors with their time slots
  static Future<List<Map<String, dynamic>>> getAllDoctors() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/doctor'),
        headers: {
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> doctors = json.decode(response.body);
        return doctors.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Failed to load doctors: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching doctors: $e');
    }
  }

  // Update doctor time slots by doctorId (admin use)
  static Future<Map<String, dynamic>> updateDoctorTimeSlots(
    String doctorId,
    List<String> timeSlots,
  ) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/doctor/$doctorId'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'availableTimeSlots': timeSlots,
        }),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Failed to update time slots: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating time slots: $e');
    }
  }

  // Fetch the logged-in doctor's time slots using JWT
  static Future<List<String>> getMyTimeSlots(String jwt) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/doctor/me/time-slots'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $jwt',
        },
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return List<String>.from(data['availableTimeSlots'] ?? []);
      } else {
        throw Exception('Failed to load time slots: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching time slots: $e');
    }
  }

  // Update the logged-in doctor's time slots using JWT
  static Future<void> updateMyTimeSlots(String jwt, List<String> timeSlots) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/doctor/me/time-slots'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $jwt',
        },
        body: json.encode({'availableTimeSlots': timeSlots}),
      );
      if (response.statusCode != 200) {
        throw Exception('Failed to update time slots: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error updating time slots: $e');
    }
  }
}