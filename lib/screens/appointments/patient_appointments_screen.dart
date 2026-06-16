import 'package:flutter/material.dart';
import '../../models/appointment.dart';
import '../../services/auth_service.dart';
import '../../services/mock_data_service.dart';
import '../../utils/theme.dart';
import '../../widgets/custom_card.dart';
import '../patient/doctor_list_screen.dart';
import '../../utils/avatar_utils.dart';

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
            indicatorColor: AppTheme.secondary,
            indicatorSize: TabBarIndicatorSize.label,
            indicatorWeight: 3,
            labelColor: AppTheme.primary,
            labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, fontFamily: 'Poppins'),
            unselectedLabelColor: AppTheme.textLight,
            unselectedLabelStyle: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, fontFamily: 'Poppins'),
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
                .where((appt) => appt.status == 'pending' || appt.status == 'accepted')
                .toList();
            final completed = appointments
                .where((appt) => appt.status == 'completed')
                .toList();
            final cancelled = appointments
                .where((appt) => appt.status == 'cancelled' || appt.status == 'rejected')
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
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isUpcoming ? Icons.calendar_month_outlined : Icons.folder_off_outlined,
                size: 52,
                color: AppTheme.textLight,
              ),
              const SizedBox(height: 16),
              Text(
                isUpcoming ? 'No upcoming appointments' : 'No appointments found',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                isUpcoming
                    ? 'Book a consultation with a specialist.'
                    : 'Your scheduled consultation history will appear here.',
                style: const TextStyle(fontSize: 13, color: AppTheme.textLight),
                textAlign: TextAlign.center,
              ),
              if (isUpcoming) ...[
                const SizedBox(height: 20),
                ElevatedButton(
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
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('Find Doctors'),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final appt = list[index];
        final formattedDate = "${appt.date.day}/${appt.date.month}/${appt.date.year}";

        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: CustomCard(
            borderRadius: BorderRadius.circular(20),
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
                if (isUpcoming) ...[
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                            side: BorderSide(color: Colors.red.shade200, width: 1.2),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () => _cancelAppointment(context, appt.id),
                          child: const Text('Cancel Session', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      if (appt.mode == 'Online' && appt.status == 'accepted') ...[
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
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
                            child: const Text('Join Consultation', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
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
                MockDataService().updateAppointmentStatus(apptId, 'cancelled');
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Appointment Cancelled - Request has been updated.'),
                    backgroundColor: AppTheme.primary,
                  ),
                );
              },
              child: const Text('Yes, Cancel Session'),
            ),
          ],
        );
      },
    );
  }
}
