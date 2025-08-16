import 'dart:convert';
import 'package:http/http.dart' as http;

void main() async {
  // Test the patient API endpoint
  const String baseUrl = 'http://localhost:3000';

  print('Testing patient API endpoint...\n');

  // You'll need to replace this with a valid JWT token
  // You can get this by logging in through the app and checking SharedPreferences
  const String testToken = 'YOUR_JWT_TOKEN_HERE';

  try {
    final response = await http.get(
      Uri.parse('$baseUrl/patient/my'),
      headers: {
        'Authorization': 'Bearer $testToken',
        'Content-Type': 'application/json',
      },
    );

    print('Response Status: ${response.statusCode}');
    print('Response Headers: ${response.headers}');
    print('Response Body: ${response.body}\n');

    if (response.statusCode == 200) {
      final List<dynamic> patients = jsonDecode(response.body);
      print('Number of patients: ${patients.length}');

      for (int i = 0; i < patients.length; i++) {
        final patient = patients[i];
        print('\n--- Patient ${i + 1} ---');
        print('ID: ${patient['id']}');
        print('Name: ${patient['name']}');
        print('Email: ${patient['email']}');
        print('Contact: ${patient['contactNumber']}');
        print('Address: ${patient['address']}');
        print('DOB: ${patient['dateOfBirth']}');
        print('Gender: ${patient['gender']}');
        print('Available keys: ${patient.keys.toList()}');
      }
    } else {
      print('Error: ${response.statusCode} - ${response.body}');
    }
  } catch (e) {
    print('Exception: $e');
  }
}
