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
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: SafeArea(
        bottom: true,
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          backgroundColor: Colors.white,
          elevation: 8,
          indicatorColor: AppTheme.primaryLight,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded, color: AppTheme.primary),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.search_rounded),
              selectedIcon: Icon(Icons.search_rounded, color: AppTheme.primary),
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
    );
  }
}
