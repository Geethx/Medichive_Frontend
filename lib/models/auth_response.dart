// lib/models/auth_response.dart
import 'doctor.dart';

class AuthResponse {
  final String accessToken;
  final String? refreshToken;
  final Doctor doctor;

  AuthResponse({
    required this.accessToken,
    this.refreshToken,
    required this.doctor,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      accessToken: json['accessToken'] ?? '',
      refreshToken: json['refreshToken'],
      doctor: Doctor.fromJson(json['doctor'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'access_token': accessToken,
      'refresh_token': refreshToken,
      'doctor': doctor.toJson(),
    };
  }
}