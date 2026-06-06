import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/mock_data_service.dart';
import '../../utils/theme.dart';
import '../../widgets/health_metric_card.dart';
import '../../widgets/custom_card.dart';
import '../doctor/patient_health_details_screen.dart';
import 'doctor_list_screen.dart';

class PatientHomeScreen extends StatelessWidget {
  final Function(int)? onTabSelect;

  const PatientHomeScreen({super.key, this.onTabSelect});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authService = AuthService();
    final patientId = authService.currentUserId ?? 'pat_1';
    final patient = MockDataService().getPatientById(patientId) ?? MockDataService().getPatients().first;
    
    // Get upcoming appointments
    final appointments = MockDataService()
        .getAppointmentsForPatient(patient.id)
        .where((appt) => appt.status == 'Upcoming' || appt.status == 'Requested')
        .toList();

    final double screenWidth = MediaQuery.of(context).size.width;
    final double childAspectRatio = screenWidth < 380 ? 0.95 : 1.10;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Good Morning 👋',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textLight,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        patient.name,
                        style: theme.textTheme.headlineLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2F8F0),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFC2F1E0), width: 1.5),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.watch_rounded,
                          color: AppTheme.secondary,
                          size: 16,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Syncing',
                          style: TextStyle(
                            color: AppTheme.secondary,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: 4),
                        _PulseDot(),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // Emergency Smartwatch Alert / Banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primary,
                      AppTheme.primary.withOpacity(0.85),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primary.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Colors.white24,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.shield_outlined,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Active Vitals Guard',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Your smartwatch is continuously analyzing cardiac patterns and oxygen levels.',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 11,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Smartwatch Vitals Grid
              Text(
                'Smartwatch Health Vitals',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: childAspectRatio,
                children: [
                  HealthMetricCard(
                    title: 'Heart Rate',
                    value: '${patient.heartRate}',
                    unit: 'bpm',
                    status: 'Normal',
                    icon: Icons.favorite_rounded,
                    themeColor: AppTheme.heartRate,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PatientHealthDetailsScreen(patientId: patient.id),
                        ),
                      );
                    },
                  ),
                  HealthMetricCard(
                    title: 'Blood Oxygen',
                    value: '${patient.spO2}',
                    unit: '%',
                    status: patient.spO2 >= 95 ? 'Healthy' : 'Low',
                    icon: Icons.opacity_rounded,
                    themeColor: AppTheme.spO2,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PatientHealthDetailsScreen(patientId: patient.id),
                        ),
                      );
                    },
                  ),
                  HealthMetricCard(
                    title: 'Steps Count',
                    value: '${patient.steps}',
                    unit: 'steps',
                    status: '84% Goal',
                    icon: Icons.directions_run_rounded,
                    themeColor: AppTheme.steps,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PatientHealthDetailsScreen(patientId: patient.id),
                        ),
                      );
                    },
                  ),
                  HealthMetricCard(
                    title: 'Sleep Tracker',
                    value: '${patient.sleepHours}',
                    unit: 'hrs',
                    status: 'Good Rest',
                    icon: Icons.bedtime_rounded,
                    themeColor: AppTheme.sleep,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PatientHealthDetailsScreen(patientId: patient.id),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // Upcoming Appointment Info
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Upcoming Appointment',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (appointments.isNotEmpty)
                    TextButton(
                      onPressed: () {
                        if (onTabSelect != null) {
                          onTabSelect!(2); // Switch to Appointments tab
                        }
                      },
                      child: const Text('See All'),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (appointments.isEmpty)
                CustomCard(
                  child: Column(
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 40,
                        color: AppTheme.textLight,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'No Upcoming Consultations',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Keep up with your health screenings and schedule a virtual or clinical visit.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.textLight,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => Scaffold(
                                appBar: AppBar(title: const Text("Search Doctors")),
                                body: const DoctorListScreen(),
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Book Doctor Appointment'),
                      ),
                    ],
                  ),
                )
              else
                ...appointments.take(1).map((appt) {
                  final formattedDate = "${appt.date.day}/${appt.date.month}/${appt.date.year}";
                  return CustomCard(
                    onTap: () {
                      if (appt.mode == 'Online') {
                        final roomId = "${appt.doctorId}_${appt.patientId}_${appt.id}";
                        final patientName = AuthService().currentUserName ?? appt.patientName;
                        Navigator.pushNamed(context, '/video_call', arguments: {
                          'roomId': roomId,
                          'userName': patientName,
                        });
                      }
                    },
                    borderSide: const BorderSide(color: AppTheme.primaryLight, width: 2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: const BoxDecoration(
                                color: AppTheme.primaryLight,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.calendar_month_rounded,
                                color: AppTheme.primary,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    appt.doctorName,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.textDark,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    appt.doctorSpecialization,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppTheme.textLight,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: appt.mode == 'Online' ? const Color(0xFFE0F2FE) : const Color(0xFFFEF3C7),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                appt.mode,
                                style: TextStyle(
                                  color: appt.mode == 'Online' ? const Color(0xFF0369A1) : const Color(0xFFB45309),
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Divider(),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.date_range_outlined, size: 16, color: AppTheme.textLight),
                                const SizedBox(width: 6),
                                Text(
                                  formattedDate,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppTheme.textDark,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                const Icon(Icons.access_time, size: 16, color: AppTheme.textLight),
                                const SizedBox(width: 6),
                                Text(
                                  appt.timeSlot,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppTheme.textDark,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: appt.status == 'Upcoming' ? const Color(0xFFE2F8F0) : const Color(0xFFEFF6FF),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                appt.status,
                                style: TextStyle(
                                  color: appt.status == 'Upcoming' ? AppTheme.secondary : AppTheme.primary,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (appt.mode == 'Online' && appt.status == 'Upcoming') ...[
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.secondary,
                              ),
                              onPressed: () {
                                final roomId = "${appt.doctorId}_${appt.patientId}_${appt.id}";
                                final patientName = AuthService().currentUserName ?? appt.patientName;
                                Navigator.pushNamed(context, '/video_call', arguments: {
                                  'roomId': roomId,
                                  'userName': patientName,
                                });
                              },
                              icon: const Icon(Icons.video_call_rounded, color: Colors.white),
                              label: const Text('Start Video Call'),
                            ),
                          ),
                        ]
                      ],
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }
}

class _PulseDot extends StatefulWidget {
  const _PulseDot();

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.3, end: 1.0).animate(_controller),
      child: Container(
        height: 8,
        width: 8,
        decoration: const BoxDecoration(
          color: AppTheme.secondary,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
