import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/doctor.dart';
import '../services/database_service.dart';



class AuthProvider extends ChangeNotifier {
  Doctor? _currentDoctor;
  bool _isLoading = false;
  bool _isAuthenticated = false;

  Doctor? get currentDoctor => _currentDoctor;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;

  Future<void> login(String email, String password) async {
    _setLoading(true);
    
    try {
      final result = await DatabaseService.loginDoctor(
        email: email,
        password: password,
      );
      
      if (result['success'] == true) {
        _currentDoctor = Doctor.fromJson(result['doctor']);
        _isAuthenticated = true;
        
        // Save to local storage
        await _saveDoctorData();
      } else {
        throw Exception(result['message'] ?? 'Login failed');
      }
    } catch (e) {
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String designation,
    required String phoneNumber,
  }) async {
    _setLoading(true);
    
    try {
      final result = await DatabaseService.registerDoctor(
        name: name,
        email: email,
        password: password,
        designation: designation,
        phone: phoneNumber,
      );
      
      if (result['success'] == true) {
        // Don't auto-login after registration
        // Just return success, user will need to login manually
        _currentDoctor = null;
        _isAuthenticated = false;
      } else {
        throw Exception(result['message'] ?? 'Registration failed');
      }
    } catch (e) {
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  // Test database connection for debugging
  Future<void> testDatabaseConnection() async {
    try {
      final result = await DatabaseService.testDatabaseConnection();
      if (result['success'] == true) {
        print('Database connection test successful: ${result['message']}');
        print('Doctors table exists: ${result['doctors_table_exists']}');
        print('Current doctor count: ${result['doctor_count']}');
        if (result['table_structure'] != null) {
          print('Table structure: ${result['table_structure']}');
        }
      } else {
        print('Database connection test failed: ${result['message']}');
        throw Exception(result['message']);
      }
    } catch (e) {
      print('Error testing database connection: $e');
      rethrow;
    }
  }

  Future<void> logout() async {
    _currentDoctor = null;
    _isAuthenticated = false;
    
    // Clear local storage
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('doctor_data');
    
    notifyListeners();
  }

  Future<void> checkAuthStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final doctorData = prefs.getString('doctor_data');
    
    if (doctorData != null) {
      try {
        final doctorJson = jsonDecode(doctorData);
        _currentDoctor = Doctor.fromJson(doctorJson);
        _isAuthenticated = true;
        notifyListeners();
      } catch (e) {
        await logout();
      }
    }
  }

  Future<void> _saveDoctorData() async {
    if (_currentDoctor != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('doctor_data', jsonEncode(_currentDoctor!.toJson()));
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}
