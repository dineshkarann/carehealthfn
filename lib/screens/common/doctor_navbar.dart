import 'package:flutter/material.dart';
import '../../utils/theme.dart';
import '../doctor/doctor_dashboard_screen.dart';
import '../doctor/patient_list_screen.dart';
import '../appointments/appointment_management_screen.dart';
import '../doctor/doctor_profile_screen.dart';

class DoctorNavbar extends StatefulWidget {
  const DoctorNavbar({super.key});

  @override
  State<DoctorNavbar> createState() => _DoctorNavbarState();
}

class _DoctorNavbarState extends State<DoctorNavbar> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      DoctorDashboardScreen(onTabSelect: (index) {
        setState(() {
          _currentIndex = index;
        });
      }),
      const DoctorPatientsScreen(),
      const AppointmentManagementScreen(),
      const DoctorProfileScreen(),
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
              indicatorColor: AppTheme.secondaryLight,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard_rounded, color: AppTheme.secondary),
                  label: 'Dashboard',
                ),
                NavigationDestination(
                  icon: Icon(Icons.people_outline_rounded),
                  selectedIcon: Icon(Icons.people_rounded, color: AppTheme.secondary),
                  label: 'Patients',
                ),
                NavigationDestination(
                  icon: Icon(Icons.pending_actions_outlined),
                  selectedIcon: Icon(Icons.pending_actions_rounded, color: AppTheme.secondary),
                  label: 'Requests',
                ),
                NavigationDestination(
                  icon: Icon(Icons.account_box_outlined),
                  selectedIcon: Icon(Icons.account_box_rounded, color: AppTheme.secondary),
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
