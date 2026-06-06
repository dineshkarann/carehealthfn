import 'package:flutter/material.dart';
import '../../models/appointment.dart';
import '../../services/auth_service.dart';
import '../../services/mock_data_service.dart';
import '../../utils/theme.dart';
import '../../widgets/custom_card.dart';

class PatientAppointmentsScreen extends StatelessWidget {
  const PatientAppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    final patientId = authService.currentUserId ?? 'pat_1';
    final dataService = MockDataService();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(
          title: const Text('My Consultations'),
          automaticallyImplyLeading: false,
          bottom: const TabBar(
            indicatorColor: AppTheme.primary,
            labelColor: AppTheme.primary,
            unselectedLabelColor: AppTheme.textLight,
            indicatorSize: TabBarIndicatorSize.tab,
            tabs: [
              Tab(text: 'Upcoming'),
              Tab(text: 'Completed'),
              Tab(text: 'Cancelled'),
            ],
          ),
        ),
        body: ListenableBuilder(
          listenable: dataService,
          builder: (context, _) {
            final appointments = dataService.getAppointmentsForPatient(patientId);

            final upcoming = appointments
                .where((appt) => appt.status == 'Upcoming' || appt.status == 'Requested')
                .toList();
            final completed = appointments
                .where((appt) => appt.status == 'Completed')
                .toList();
            final cancelled = appointments
                .where((appt) => appt.status == 'Cancelled')
                .toList();

            return TabBarView(
              children: [
                _buildAppointmentList(context, upcoming, isUpcoming: true),
                _buildAppointmentList(context, completed),
                _buildAppointmentList(context, cancelled),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildAppointmentList(
    BuildContext context,
    List<Appointment> list, {
    bool isUpcoming = false,
  }) {
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isUpcoming ? Icons.calendar_month_outlined : Icons.folder_off_outlined,
              size: 52,
              color: AppTheme.textLight,
            ),
            const SizedBox(height: 12),
            const Text(
              'No appointments found',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Your scheduled consultation history will appear here.',
              style: TextStyle(fontSize: 12, color: AppTheme.textLight),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final appt = list[index];
        final formattedDate = "${appt.date.day}/${appt.date.month}/${appt.date.year}";

        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: CustomCard(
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
                        Icons.medical_services_outlined,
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
                    _buildModeBadge(appt.mode),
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
                        const Icon(Icons.date_range_rounded, size: 16, color: AppTheme.textLight),
                        const SizedBox(width: 6),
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
                    Row(
                      children: [
                        const Icon(Icons.access_time_rounded, size: 16, color: AppTheme.textLight),
                        const SizedBox(width: 6),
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
                    _buildStatusBadge(appt.status),
                  ],
                ),
                if (isUpcoming) ...[
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                            side: const BorderSide(color: Colors.red, width: 1.2),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: () => _cancelAppointment(context, appt.id),
                          child: const Text('Cancel Session', style: TextStyle(fontSize: 13)),
                        ),
                      ),
                      if (appt.mode == 'Online' && appt.status == 'Upcoming') ...[
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.secondary,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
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
                            child: const Text('Join Consultation', style: TextStyle(fontSize: 13)),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildModeBadge(String mode) {
    final isOnline = mode == 'Online';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isOnline ? const Color(0xFFE0F2FE) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        mode,
        style: TextStyle(
          color: isOnline ? const Color(0xFF0369A1) : AppTheme.textLight,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bgColor;
    Color textColor;

    switch (status) {
      case 'Upcoming':
        bgColor = const Color(0xFFE2F8F0);
        textColor = AppTheme.secondary;
        break;
      case 'Requested':
        bgColor = const Color(0xFFEFF6FF);
        textColor = AppTheme.primary;
        break;
      case 'Completed':
        bgColor = const Color(0xFFF1F5F9);
        textColor = AppTheme.textLight;
        break;
      case 'Cancelled':
        bgColor = const Color(0xFFFEE2E2);
        textColor = Colors.red;
        break;
      default:
        bgColor = const Color(0xFFF1F5F9);
        textColor = AppTheme.textDark;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: textColor,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void _cancelAppointment(BuildContext context, String apptId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Cancel Appointment?'),
          content: const Text('Are you sure you want to cancel this consultation? This action cannot be undone.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('No, Keep It'),
            ),
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              onPressed: () {
                MockDataService().updateAppointmentStatus(apptId, 'Cancelled');
                Navigator.pop(context);
              },
              child: const Text('Yes, Cancel Session'),
            ),
          ],
        );
      },
    );
  }
}
