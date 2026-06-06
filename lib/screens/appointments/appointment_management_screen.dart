import 'package:flutter/material.dart';
import '../../models/appointment.dart';
import '../../services/auth_service.dart';
import '../../services/mock_data_service.dart';
import '../../utils/theme.dart';
import '../../widgets/custom_card.dart';

class AppointmentManagementScreen extends StatelessWidget {
  const AppointmentManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();
    final doctorId = authService.currentUserId ?? 'doc_1';
    final dataService = MockDataService();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(
          title: const Text('Manage Appointments'),
          automaticallyImplyLeading: false,
          bottom: const TabBar(
            indicatorColor: AppTheme.secondary,
            labelColor: AppTheme.secondary,
            unselectedLabelColor: AppTheme.textLight,
            indicatorSize: TabBarIndicatorSize.tab,
            tabs: [
              Tab(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.pending_actions_rounded, size: 18),
                    SizedBox(width: 8),
                    Text('Requests'),
                  ],
                ),
              ),
              Tab(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.calendar_month_rounded, size: 18),
                    SizedBox(width: 8),
                    Text('My Schedule'),
                  ],
                ),
              ),
            ],
          ),
        ),
        body: ListenableBuilder(
          listenable: dataService,
          builder: (context, _) {
            final appointments = dataService.getAppointmentsForDoctor(doctorId);

            final requests = appointments.where((appt) => appt.status == 'Requested').toList();
            final active = appointments.where((appt) => appt.status == 'Upcoming').toList();

            return TabBarView(
              children: [
                _buildRequestsList(context, requests),
                _buildScheduleList(context, active),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildRequestsList(BuildContext context, List<Appointment> list) {
    if (list.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.checklist_rounded, size: 52, color: AppTheme.textLight),
            SizedBox(height: 12),
            Text(
              'No pending requests',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppTheme.textDark,
              ),
            ),
            SizedBox(height: 6),
            Text(
              'New appointments from patients will show up here.',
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
            borderSide: const BorderSide(color: Color(0xFFEFF6FF), width: 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      appt.patientName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                    _buildModeBadge(appt.mode),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.calendar_month_outlined, size: 14, color: AppTheme.textLight),
                    const SizedBox(width: 6),
                    Text(
                      formattedDate,
                      style: const TextStyle(color: AppTheme.textDark, fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(width: 20),
                    const Icon(Icons.access_time_rounded, size: 14, color: AppTheme.textLight),
                    const SizedBox(width: 6),
                    Text(
                      appt.timeSlot,
                      style: const TextStyle(color: AppTheme.textDark, fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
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
                        onPressed: () {
                          MockDataService().updateAppointmentStatus(appt.id, 'Cancelled');
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Appointment rejected.')),
                          );
                        },
                        child: const Text('Reject', style: TextStyle(fontSize: 13)),
                      ),
                    ),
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
                          MockDataService().updateAppointmentStatus(appt.id, 'Upcoming');
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Appointment accepted and added to schedule.')),
                          );
                        },
                        child: const Text('Accept', style: TextStyle(fontSize: 13)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildScheduleList(BuildContext context, List<Appointment> list) {
    if (list.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.calendar_month_outlined, size: 52, color: AppTheme.textLight),
            SizedBox(height: 12),
            Text(
              'No active schedule',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppTheme.textDark,
              ),
            ),
            SizedBox(height: 6),
            Text(
              'Accepted upcoming appointments will appear here.',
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
            borderSide: const BorderSide(color: Color(0xFFE2F8F0), width: 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      appt.patientName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                    _buildModeBadge(appt.mode),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.calendar_month_outlined, size: 14, color: AppTheme.textLight),
                    const SizedBox(width: 6),
                    Text(
                      formattedDate,
                      style: const TextStyle(color: AppTheme.textDark, fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(width: 20),
                    const Icon(Icons.access_time_rounded, size: 14, color: AppTheme.textLight),
                    const SizedBox(width: 6),
                    Text(
                      appt.timeSlot,
                      style: const TextStyle(color: AppTheme.textDark, fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 12),
                Row(
                  children: [
                    if (appt.mode == 'Online') ...[
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.secondary,
                            side: const BorderSide(color: AppTheme.secondary, width: 1.2),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: () {
                            final roomId = "${appt.doctorId}_${appt.patientId}_${appt.id}";
                            final doctorName = AuthService().currentUserName ?? appt.doctorName;
                            Navigator.pushNamed(context, '/video_call', arguments: {
                              'roomId': roomId,
                              'userName': doctorName,
                            });
                          },
                          icon: const Icon(Icons.videocam_rounded, size: 18),
                          label: const Text('Start Consultation', style: TextStyle(fontSize: 13)),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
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
                          MockDataService().updateAppointmentStatus(appt.id, 'Completed');
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Appointment marked as completed.')),
                          );
                        },
                        child: const Text('Mark Completed', style: TextStyle(fontSize: 13)),
                      ),
                    ),
                  ],
                ),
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
}
