import 'package:flutter/material.dart';
import '../models/doctor.dart';
import '../models/patient.dart';
import '../models/appointment.dart';

class MockDataService extends ChangeNotifier {
  static final MockDataService _instance = MockDataService._internal();
  factory MockDataService() => _instance;

  final List<Doctor> _doctors = [];
  final List<Patient> _patients = [];
  final List<Appointment> _appointments = [];

  MockDataService._internal() {
    _initializeData();
  }

  void _initializeData() {
    // Populate Mock Doctors
    _doctors.addAll([
      const Doctor(
        id: 'doc_1',
        name: 'Dr. Sarah Connor',
        specialization: 'Cardiologist',
        hospital: 'City General Hospital',
        experienceYears: 12,
        rating: 4.9,
        consultationFee: 150.0,
        about: 'Dr. Sarah Connor is a leading cardiovascular physician with over 12 years of experience. She specializes in wearable health monitor integration, heart valve disorders, and preventative care.',
        isAvailableOnline: true,
        imageUrl: 'https://images.unsplash.com/photo-1559839734-2b71ea197ec2?w=300&auto=format&fit=crop&q=80',
        availableSlots: ['09:00 AM', '10:30 AM', '02:00 PM', '04:30 PM'],
      ),
      const Doctor(
        id: 'doc_2',
        name: 'Dr. James Carter',
        specialization: 'Neurologist',
        hospital: 'Mayo Clinic Center',
        experienceYears: 8,
        rating: 4.8,
        consultationFee: 180.0,
        about: 'Dr. James Carter focuses on neurological diagnostics, cognitive health, sleep science, and central nervous system rehabilitation. He works closely with medical IoT sensors.',
        isAvailableOnline: false,
        imageUrl: 'https://images.unsplash.com/photo-1622253692010-333f2da6031d?w=300&auto=format&fit=crop&q=80',
        availableSlots: ['11:00 AM', '01:30 PM', '03:00 PM'],
      ),
      const Doctor(
        id: 'doc_3',
        name: 'Dr. Emily Ross',
        specialization: 'Pediatrician',
        hospital: 'Children\'s Mercy Hospital',
        experienceYears: 10,
        rating: 4.9,
        consultationFee: 120.0,
        about: 'Dr. Emily Ross is dedicated to childhood development and family-centered health models. She uses digital smartwatch tracking to support wellness profiles for young teens.',
        isAvailableOnline: true,
        imageUrl: 'https://images.unsplash.com/photo-1594824813573-246434de83fb?w=300&auto=format&fit=crop&q=80',
        availableSlots: ['08:30 AM', '10:00 AM', '11:30 AM', '03:30 PM'],
      ),
      const Doctor(
        id: 'doc_4',
        name: 'Dr. Robert Chen',
        specialization: 'Dermatologist',
        hospital: 'Metro Skin & laser Clinic',
        experienceYears: 15,
        rating: 4.7,
        consultationFee: 140.0,
        about: 'Dr. Robert Chen specializes in medical and surgical dermatology, including screening for skin neoplasms and prescribing optimized lifestyle programs.',
        isAvailableOnline: true,
        imageUrl: 'https://images.unsplash.com/photo-1612349317150-e413f6a5b16d?w=300&auto=format&fit=crop&q=80',
        availableSlots: ['02:30 PM', '04:00 PM', '05:00 PM'],
      ),
    ]);

    // Populate Mock Patients with physiological smartwatch records
    _patients.addAll([
      const Patient(
        id: 'pat_1',
        name: 'Alex Rivera',
        email: 'alex@patientcare.com',
        age: 28,
        gender: 'Male',
        avatarUrl: 'https://images.unsplash.com/photo-1539571696357-5a69c17a67c6?w=200&auto=format&fit=crop&q=80',
        heartRate: 72,
        spO2: 98,
        steps: 8420,
        sleepHours: 7.5,
        historicalHeartRate: [68, 70, 75, 72, 80, 85, 72, 70, 71, 73, 72],
        historicalSpO2: [98, 98, 97, 98, 99, 98, 98, 98, 97, 99, 98],
        historicalSteps: [5400, 6200, 7100, 4800, 8420, 10500, 8420],
        historicalSleepHours: [6.8, 7.2, 8.0, 5.5, 7.5, 7.0, 7.5],
        weeklyHeartRate: [72, 74, 76, 73, 75, 78, 72],
        weeklySpO2: [98, 98, 97, 98, 98, 99, 98],
      ),
      const Patient(
        id: 'pat_2',
        name: 'Maria Santos',
        email: 'maria@patientcare.com',
        age: 45,
        gender: 'Female',
        avatarUrl: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=200&auto=format&fit=crop&q=80',
        heartRate: 85,
        spO2: 95,
        steps: 3210,
        sleepHours: 5.8,
        historicalHeartRate: [82, 85, 90, 88, 84, 85, 87, 85, 83, 86, 85],
        historicalSpO2: [96, 95, 95, 96, 94, 95, 95, 96, 95, 94, 95],
        historicalSteps: [2500, 3100, 4000, 1900, 3210, 5400, 3210],
        historicalSleepHours: [6.0, 5.5, 6.2, 5.0, 5.8, 6.5, 5.8],
        weeklyHeartRate: [84, 86, 85, 83, 85, 87, 85],
        weeklySpO2: [95, 95, 96, 95, 94, 95, 95],
      ),
      const Patient(
        id: 'pat_temp',
        name: 'John Doe',
        email: 'patient@patientcare.com',
        age: 32,
        gender: 'Male',
        avatarUrl: 'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200&auto=format&fit=crop&q=80',
        heartRate: 68,
        spO2: 99,
        steps: 10540,
        sleepHours: 8.2,
        historicalHeartRate: [64, 66, 72, 69, 75, 70, 68, 67, 69, 68, 68],
        historicalSpO2: [99, 99, 98, 99, 99, 99, 99, 98, 99, 99, 99],
        historicalSteps: [8200, 9500, 11200, 7600, 10540, 12000, 10540],
        historicalSleepHours: [7.8, 8.0, 7.5, 8.5, 8.2, 8.0, 8.2],
        weeklyHeartRate: [68, 67, 69, 71, 68, 70, 68],
        weeklySpO2: [99, 99, 98, 99, 99, 99, 99],
      ),
    ]);

    // Populate Mock Appointments
    final today = DateTime.now();
    final tomorrow = today.add(const Duration(days: 1));
    final yesterday = today.subtract(const Duration(days: 1));

    _appointments.addAll([
      Appointment(
        id: 'appt_1',
        patientId: 'pat_1',
        patientName: 'Alex Rivera',
        doctorId: 'doc_1',
        doctorName: 'Dr. Sarah Connor',
        doctorSpecialization: 'Cardiologist',
        date: tomorrow,
        timeSlot: '10:30 AM',
        mode: 'Online',
        status: 'Upcoming',
      ),
      Appointment(
        id: 'appt_2',
        patientId: 'pat_1',
        patientName: 'Alex Rivera',
        doctorId: 'doc_2',
        doctorName: 'Dr. James Carter',
        doctorSpecialization: 'Neurologist',
        date: yesterday,
        timeSlot: '01:30 PM',
        mode: 'Offline',
        status: 'Completed',
      ),
      Appointment(
        id: 'appt_3',
        patientId: 'pat_2',
        patientName: 'Maria Santos',
        doctorId: 'doc_1',
        doctorName: 'Dr. Sarah Connor',
        doctorSpecialization: 'Cardiologist',
        date: today,
        timeSlot: '09:00 AM',
        mode: 'Online',
        status: 'Requested',
      ),
      Appointment(
        id: 'appt_4',
        patientId: 'pat_1',
        patientName: 'Alex Rivera',
        doctorId: 'doc_3',
        doctorName: 'Dr. Emily Ross',
        doctorSpecialization: 'Pediatrician',
        date: today.add(const Duration(days: 4)),
        timeSlot: '10:00 AM',
        mode: 'Online',
        status: 'Cancelled',
      ),
      Appointment(
        id: 'appt_5',
        patientId: 'pat_temp',
        patientName: 'John Doe',
        doctorId: 'doc_1',
        doctorName: 'Dr. Sarah Connor',
        doctorSpecialization: 'Cardiologist',
        date: today,
        timeSlot: '02:00 PM',
        mode: 'Online',
        status: 'Requested',
      ),
    ]);
  }

  // Doctors
  List<Doctor> getDoctors({String? query}) {
    if (query == null || query.isEmpty) {
      return List.unmodifiable(_doctors);
    }
    final q = query.toLowerCase();
    return _doctors.where((d) {
      return d.name.toLowerCase().contains(q) ||
          d.specialization.toLowerCase().contains(q) ||
          d.hospital.toLowerCase().contains(q);
    }).toList();
  }

  Doctor? getDoctorById(String id) {
    try {
      return _doctors.firstWhere((d) => d.id == id);
    } catch (_) {
      return null;
    }
  }

  // Patients
  List<Patient> getPatients() {
    return List.unmodifiable(_patients);
  }

  Patient? getPatientById(String id) {
    try {
      return _patients.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  List<Patient> getPatientsForDoctor(String doctorId) {
    // Return all patients that have appointments with this doctor
    final patientIds = _appointments
        .where((appt) => appt.doctorId == doctorId)
        .map((appt) => appt.patientId)
        .toSet();
    
    // Fallback: If no patients, return all patients for preview
    if (patientIds.isEmpty) {
      return List.unmodifiable(_patients);
    }
    return _patients.where((p) => patientIds.contains(p.id)).toList();
  }

  // Appointments
  List<Appointment> getAppointmentsForPatient(String patientId) {
    return _appointments.where((appt) => appt.patientId == patientId).toList();
  }

  List<Appointment> getAppointmentsForDoctor(String doctorId) {
    return _appointments.where((appt) => appt.doctorId == doctorId).toList();
  }

  void createAppointment(Appointment appt) {
    _appointments.add(appt);
    notifyListeners();
  }

  void updateAppointmentStatus(String appointmentId, String newStatus) {
    final idx = _appointments.indexWhere((appt) => appt.id == appointmentId);
    if (idx != -1) {
      _appointments[idx] = _appointments[idx].copyWith(status: newStatus);
      notifyListeners();
    }
  }

  // Registry modifications
  void registerPatient(Patient patient) {
    _patients.add(patient);
    notifyListeners();
  }

  void registerDoctor(Doctor doctor) {
    _doctors.add(doctor);
    notifyListeners();
  }
}
