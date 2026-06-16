import 'package:flutter/material.dart';
import '../../utils/theme.dart';
import '../patient/patient_home_screen.dart';
import '../patient/doctor_list_screen.dart';
import '../appointments/patient_appointments_screen.dart';
import '../patient/patient_profile_screen.dart';

class PatientNavbar extends StatefulWidget {
  const PatientNavbar({super.key});

  @override
  State<PatientNavbar> createState() => _PatientNavbarState();
}

class _PatientNavbarState extends State<PatientNavbar> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      PatientHomeScreen(onTabSelect: (index) {
        setState(() {
          _currentIndex = index;
        });
      }),
      const DoctorListScreen(),
      const PatientAppointmentsScreen(),
      const PatientProfileScreen(),
    ];

    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: SafeArea(
        bottom: true,
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 20,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: NavigationBar(
              selectedIndex: _currentIndex,
              onDestinationSelected: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              backgroundColor: Colors.white,
              elevation: 0,
              indicatorColor: AppTheme.primaryLight,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded, color: AppTheme.primary),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.medical_services_outlined),
                  selectedIcon: Icon(Icons.medical_services_rounded, color: AppTheme.primary),
                  label: 'Doctors',
                ),
                NavigationDestination(
                  icon: Icon(Icons.calendar_month_outlined),
                  selectedIcon: Icon(Icons.calendar_month_rounded, color: AppTheme.primary),
                  label: 'Appointments',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(Icons.person_rounded, color: AppTheme.primary),
                  label: 'Profile',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
