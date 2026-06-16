import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/mock_data_service.dart';
import '../../utils/theme.dart';
import '../../widgets/health_metric_card.dart';
import '../../widgets/custom_card.dart';
import '../doctor/patient_health_details_screen.dart';
import 'doctor_list_screen.dart';
import '../../utils/avatar_utils.dart';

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
        .where((appt) => appt.status == 'pending' || appt.status == 'accepted')
        .toList();

    final double screenWidth = MediaQuery.of(context).size.width;
    final double childAspectRatio = screenWidth < 380 ? 0.90 : 1.05;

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
                        'Good Morning',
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
                ],
              ),
              const SizedBox(height: 32),

              // Daily Insights Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Daily Insights',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildInsightRow(
                      icon: Icons.favorite_rounded,
                      iconColor: AppTheme.heartRate,
                      text: 'Heart Rate Normal',
                    ),
                    const SizedBox(height: 12),
                    _buildInsightRow(
                      icon: Icons.bedtime_rounded,
                      iconColor: AppTheme.sleep,
                      text: 'Sleep Quality Good',
                    ),
                    const SizedBox(height: 12),
                    _buildInsightRow(
                      icon: Icons.directions_run_rounded,
                      iconColor: AppTheme.steps,
                      text: 'Goal Progress 84%',
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.access_time_rounded, size: 14, color: AppTheme.textLight),
                        const SizedBox(width: 6),
                        Text(
                          'Updated 2 mins ago',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppTheme.textLight,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Quick Actions Section
              Text(
                'Quick Actions',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 2.2,
                children: [
                  _buildQuickActionCard(
                    context,
                    title: 'Find Doctor',
                    icon: Icons.search_rounded,
                    color: AppTheme.primary,
                    onTap: () {
                      if (onTabSelect != null) {
                        onTabSelect!(1);
                      } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => Scaffold(
                              appBar: AppBar(title: const Text("Find Doctor")),
                              body: const DoctorListScreen(),
                            ),
                          ),
                        );
                      }
                    },
                  ),
                  _buildQuickActionCard(
                    context,
                    title: 'Book Appointment',
                    icon: Icons.calendar_month_rounded,
                    color: AppTheme.secondary,
                    onTap: () {
                      if (onTabSelect != null) {
                        onTabSelect!(1);
                      } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => Scaffold(
                              appBar: AppBar(title: const Text("Book Appointment")),
                              body: const DoctorListScreen(),
                            ),
                          ),
                        );
                      }
                    },
                  ),
                  _buildQuickActionCard(
                    context,
                    title: 'Video Consultation',
                    icon: Icons.videocam_rounded,
                    color: AppTheme.sleep,
                    onTap: () {
                      if (onTabSelect != null) {
                        onTabSelect!(2);
                      }
                    },
                  ),
                  _buildQuickActionCard(
                    context,
                    title: 'Medical History',
                    icon: Icons.history_rounded,
                    color: AppTheme.steps,
                    onTap: () {
                      if (onTabSelect != null) {
                        onTabSelect!(3);
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Smartwatch Vitals Grid
              Text(
                "Today's Vitals",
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
              const SizedBox(height: 32),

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
                  borderRadius: BorderRadius.circular(20),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 40,
                        color: AppTheme.textLight,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'No upcoming appointments',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Book a consultation with a specialist.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.textLight,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          if (onTabSelect != null) {
                            onTabSelect!(1);
                          } else {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => Scaffold(
                                  appBar: AppBar(title: const Text("Search Doctors")),
                                  body: const DoctorListScreen(),
                                ),
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text('Find Doctors'),
                      ),
                    ],
                  ),
                )
              else
                ...appointments.take(1).map((appt) {
                  final formattedDate = "${appt.date.day}/${appt.date.month}/${appt.date.year}";
                  return CustomCard(
                    borderRadius: BorderRadius.circular(20),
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            AvatarUtils.buildInitialsAvatar(name: appt.doctorName, radius: 24),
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
                            _buildModeBadge(appt.mode),
                            const SizedBox(width: 8),
                            _buildStatusBadge(appt.status),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Divider(),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: AppTheme.primaryLight,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(Icons.calendar_today_rounded, size: 14, color: AppTheme.primary),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    formattedDate,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppTheme.textDark,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: AppTheme.primaryLight,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(Icons.access_time_rounded, size: 14, color: AppTheme.primary),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    appt.timeSlot,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AppTheme.textDark,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (appt.mode == 'Online' && appt.status == 'accepted') ...[
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.secondary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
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
                              label: const Text('Start Video Call', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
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

  Widget _buildInsightRow({
    required IconData icon,
    required Color iconColor,
    required String text,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.08),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: iconColor, size: 16),
        ),
        const SizedBox(width: 12),
        Text(
          text,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppTheme.textDark,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.08),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      color: color,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                        height: 1.2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildModeBadge(String mode) {
    final isOnline = mode == 'Online';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isOnline ? const Color(0xFFCCFBF1) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        mode,
        style: TextStyle(
          color: isOnline ? AppTheme.secondary : AppTheme.textLight,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          fontFamily: 'Poppins',
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bgColor;
    Color textColor;
    String displayStatus;

    switch (status.toLowerCase()) {
      case 'pending':
        bgColor = const Color(0xFFFEF3C7);
        textColor = const Color(0xFFD97706);
        displayStatus = 'Pending';
        break;
      case 'accepted':
        bgColor = const Color(0xFFCCFBF1);
        textColor = AppTheme.secondary;
        displayStatus = 'Confirmed';
        break;
      case 'rejected':
        bgColor = const Color(0xFFFEE2E2);
        textColor = Colors.red;
        displayStatus = 'Rejected';
        break;
      case 'completed':
        bgColor = const Color(0xFFDBEAFE);
        textColor = const Color(0xFF3B82F6);
        displayStatus = 'Completed';
        break;
      case 'cancelled':
        bgColor = const Color(0xFFF1F5F9);
        textColor = AppTheme.textLight;
        displayStatus = 'Cancelled';
        break;
      default:
        bgColor = const Color(0xFFF1F5F9);
        textColor = AppTheme.textDark;
        displayStatus = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        displayStatus,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          fontFamily: 'Poppins',
        ),
      ),
    );
  }
}
