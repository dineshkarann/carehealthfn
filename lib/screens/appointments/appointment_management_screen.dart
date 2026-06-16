import 'package:flutter/material.dart';
import '../../models/appointment.dart';
import '../../services/auth_service.dart';
import '../../services/mock_data_service.dart';
import '../../utils/theme.dart';
import '../../widgets/custom_card.dart';
import '../../utils/avatar_utils.dart';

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
            indicatorSize: TabBarIndicatorSize.label,
            indicatorWeight: 3,
            labelColor: AppTheme.secondary,
            labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, fontFamily: 'Poppins'),
            unselectedLabelColor: AppTheme.textLight,
            unselectedLabelStyle: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, fontFamily: 'Poppins'),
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

            final today = DateTime.now();
            final todayStart = DateTime(today.year, today.month, today.day);

            final requests = appointments.where((appt) => appt.status == 'pending').toList();
            final active = appointments.where((appt) {
              final apptDate = DateTime(appt.date.year, appt.date.month, appt.date.day);
              return appt.status == 'accepted' && (apptDate.isAfter(todayStart) || apptDate.isAtSameMomentAs(todayStart));
            }).toList();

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
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final appt = list[index];
        final formattedDate = "${appt.date.day}/${appt.date.month}/${appt.date.year}";
        final fee = MockDataService().getDoctorById(appt.doctorId)?.consultationFee.toStringAsFixed(0) ?? "500";

        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: CustomCard(
            borderRadius: BorderRadius.circular(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AvatarUtils.buildInitialsAvatar(name: appt.patientName, radius: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        appt.patientName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textDark,
                        ),
                      ),
                    ),
                    _buildStatusBadge(appt.status),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildDetailRow(
                        icon: Icons.calendar_today_rounded,
                        label: 'Date',
                        value: formattedDate,
                      ),
                    ),
                    Expanded(
                      child: _buildDetailRow(
                        icon: Icons.access_time_rounded,
                        label: 'Time',
                        value: appt.timeSlot,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildDetailRow(
                        icon: Icons.videocam_outlined,
                        label: 'Mode',
                        value: appt.mode,
                      ),
                    ),
                    Expanded(
                      child: _buildDetailRow(
                        icon: Icons.monetization_on_outlined,
                        label: 'Fee',
                        value: '₹$fee',
                      ),
                    ),
                  ],
                ),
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
                        onPressed: () {
                          MockDataService().updateAppointmentStatus(appt.id, 'rejected');
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Appointment Rejected - Patient request has been declined.'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        },
                        child: const Text('Reject', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                      ),
                    ),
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
                          MockDataService().updateAppointmentStatus(appt.id, 'accepted');
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Appointment Confirmed - Added to your active schedule.'),
                              backgroundColor: AppTheme.secondary,
                            ),
                          );
                        },
                        child: const Text('Accept', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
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
                    AvatarUtils.buildInitialsAvatar(name: appt.patientName, radius: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        appt.patientName,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textDark,
                        ),
                      ),
                    ),
                    _buildModeBadge(appt.mode),
                  ],
                ),
                const SizedBox(height: 12),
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
                              fontWeight: FontWeight.w600,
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
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 16),
                Row(
                  children: [
                    if (appt.mode == 'Online') ...[
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.secondary,
                            side: const BorderSide(color: AppTheme.secondary, width: 1.2),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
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
                          label: const Text('Start Session', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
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
                          MockDataService().updateAppointmentStatus(appt.id, 'completed');
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Appointment marked as completed.')),
                          );
                        },
                        child: const Text('Mark Completed', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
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

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppTheme.primaryLight,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 14, color: AppTheme.primary),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 10, color: AppTheme.textLight),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textDark,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bgColor;
    Color textColor;

    switch (status) {
      case 'pending':
        bgColor = const Color(0xFFFEF3C7);
        textColor = const Color(0xFFD97706);
        break;
      case 'accepted':
        bgColor = const Color(0xFFCCFBF1);
        textColor = AppTheme.secondary;
        break;
      case 'rejected':
        bgColor = const Color(0xFFFEE2E2);
        textColor = Colors.red;
        break;
      case 'completed':
        bgColor = const Color(0xFFDBEAFE);
        textColor = const Color(0xFF2563EB);
        break;
      case 'cancelled':
        bgColor = const Color(0xFFF1F5F9);
        textColor = AppTheme.textLight;
        break;
      default:
        bgColor = const Color(0xFFF1F5F9);
        textColor = AppTheme.textDark;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status[0].toUpperCase() + status.substring(1),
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
