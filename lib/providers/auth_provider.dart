import 'package:flutter/foundation.dart';
import '../models/doctor.dart';
import '../services/auth_service.dart';
import 'dart:convert';
import '../models/auth_response.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  Doctor? _doctor;
  bool _isLoading = false;
  String? _errorMessage;

  Doctor? get doctor => _doctor;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _doctor != null;

  Future<void> checkAuthStatus() async {
    _isLoading = true;
    notifyListeners();

    try {
      _doctor = await _authService.getCurrentDoctor();
    } catch (e) {
      _doctor = null;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final response = await _authService.login(email, password);
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        print('Auth response DECODED: \n' + data.toString());
        final authResponse = AuthResponse.fromJson(data);
        await _authService.saveAuthData(authResponse);
        _doctor = authResponse.doctor;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        final data = json.decode(response.body);
        _errorMessage = data['message'] ?? 'Invalid credentials';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(
    String email,
    String password,
    String name, {
    String? specialization,
    String? contactNumber,
    String? nic,
    String? gender,
    List<String>? availableTimeSlots,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.register(
        email: email,
        password: password,
        name: name,
        specialization: specialization,
        contactNumber: contactNumber,
        nic: nic,
        gender: gender,
        availableTimeSlots: availableTimeSlots,
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> registerDoctor(Map<String, dynamic> doctorData) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _authService.registerDoctor(doctorData);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _authService.logout();
    _doctor = null;
    notifyListeners();
  }
}