import 'package:flutter/material.dart';
import '../models/doctor.dart';
import '../models/patient.dart';
import 'mock_data_service.dart';

class AuthService extends ChangeNotifier {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  String? _currentUserEmail;
  String? _currentUserRole; // 'patient' or 'doctor'
  String? _currentUserName;
  String? _currentUserId;

  // In-memory dynamic credentials store: email -> { password, role, id, name }
  final Map<String, Map<String, dynamic>> _registeredUsers = {};

  String? get currentUserEmail => _currentUserEmail;
  String? get currentUserRole => _currentUserRole;
  String? get currentUserName => _currentUserName;
  String? get currentUserId => _currentUserId;

  bool get isAuthenticated => _currentUserEmail != null;

  Future<bool> login(String email, String password) async {
    // Simulate API network delay
    await Future.delayed(const Duration(milliseconds: 800));

    final cleanEmail = email.trim().toLowerCase();

    // Check dynamic registration database first
    if (_registeredUsers.containsKey(cleanEmail)) {
      if (_registeredUsers[cleanEmail]!['password'] == password) {
        _currentUserEmail = cleanEmail;
        _currentUserRole = _registeredUsers[cleanEmail]!['role'] as String;
        _currentUserName = _registeredUsers[cleanEmail]!['name'] as String;
        _currentUserId = _registeredUsers[cleanEmail]!['id'] as String;
        notifyListeners();
        return true;
      } else {
        return false; // Wrong password
      }
    }

    _currentUserEmail = cleanEmail;
    
    // Role selection is NOT shown during login. Role is determined by email.
    if (_currentUserEmail == 'doctor@patientcare.com' || _currentUserEmail!.endsWith('@doctor.com')) {
      _currentUserRole = 'doctor';
      _currentUserName = 'Dr. Sarah Connor';
      _currentUserId = 'doc_1';
    } else {
      // If it's a specific mock patient email, set specific ID/Name
      if (_currentUserEmail == 'alex@patientcare.com') {
        _currentUserName = 'Alex Rivera';
        _currentUserId = 'pat_1';
      } else {
        _currentUserName = 'John Doe';
        _currentUserId = 'pat_temp';
      }
    }

    notifyListeners();
    return true;
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String role,
    required String name,
    required Map<String, dynamic> extraData,
  }) async {
    // Simulate API network delay
    await Future.delayed(const Duration(milliseconds: 800));
    final cleanEmail = email.trim().toLowerCase();

    if (_registeredUsers.containsKey(cleanEmail)) {
      return false; // Email already registered
    }

    final id = role == 'doctor'
        ? 'doc_${DateTime.now().millisecondsSinceEpoch}'
        : 'pat_${DateTime.now().millisecondsSinceEpoch}';

    _registeredUsers[cleanEmail] = {
      'password': password,
      'role': role,
      'id': id,
      'name': name,
    };

    if (role == 'doctor') {
      final newDoc = Doctor(
        id: id,
        name: name,
        specialization: extraData['specialization'] as String? ?? 'General Practitioner',
        hospital: extraData['hospital'] as String? ?? 'General Hospital',
        experienceYears: extraData['experienceYears'] as int? ?? 5,
        rating: 5.0,
        consultationFee: extraData['consultationFee'] as double? ?? 100.0,
        about: extraData['about'] as String? ?? 'Registered medical specialist using smartwatch integration.',
        isAvailableOnline: true,
        imageUrl: 'https://images.unsplash.com/photo-1622253692010-333f2da6031d?w=300&auto=format&fit=crop&q=80',
        availableSlots: const ['09:00 AM', '11:00 AM', '02:00 PM', '04:00 PM'],
      );
      MockDataService().registerDoctor(newDoc);
    } else {
      final newPat = Patient(
        id: id,
        name: name,
        email: cleanEmail,
        age: extraData['age'] as int? ?? 30,
        gender: extraData['gender'] as String? ?? 'Male',
        avatarUrl: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=200&auto=format&fit=crop&q=80',
        heartRate: 72,
        spO2: 98,
        steps: 0,
        sleepHours: 0.0,
        historicalHeartRate: const [72, 72, 72, 72, 72, 72, 72, 72, 72, 72, 72],
        historicalSpO2: const [98, 98, 98, 98, 98, 98, 98, 98, 98, 98, 98],
        historicalSteps: const [0, 0, 0, 0, 0, 0, 0],
        historicalSleepHours: const [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
        weeklyHeartRate: const [72, 72, 72, 72, 72, 72, 72],
        weeklySpO2: const [98, 98, 98, 98, 98, 98, 98],
      );
      MockDataService().registerPatient(newPat);
    }

    return true;
  }

  void logout() {
    _currentUserEmail = null;
    _currentUserRole = null;
    _currentUserName = null;
    _currentUserId = null;
    notifyListeners();
  }
}
