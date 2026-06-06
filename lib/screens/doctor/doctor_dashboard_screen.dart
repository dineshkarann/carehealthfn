import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/mock_data_service.dart';
import '../../utils/theme.dart';
import '../../widgets/custom_card.dart';
import '../../models/appointment.dart';

class DoctorDashboardScreen extends StatelessWidget {
  final Function(int)? onTabSelect;

  const DoctorDashboardScreen({super.key, this.onTabSelect});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authService = AuthService();
    final doctorId = authService.currentUserId ?? 'doc_1';
    final dataService = MockDataService();

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: dataService,
          builder: (context, _) {
            final appointments = dataService.getAppointmentsForDoctor(doctorId);
            final patients = dataService.getPatientsForDoctor(doctorId);
            
            // Computations
            final totalPatients = patients.length;
            
            final today = DateTime.now();
            final todayAppointments = appointments.where((appt) {
              return appt.date.day == today.day &&
                  appt.date.month == today.month &&
                  appt.date.year == today.year &&
                  appt.status != 'Cancelled';
            }).toList();

            final onlineConsultations = appointments.where((appt) {
              return appt.mode == 'Online' && appt.status != 'Cancelled';
            }).toList();

            final requests = appointments.where((appt) => appt.status == 'Requested').toList();

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Block
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Welcome Back',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppTheme.textLight,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            authService.currentUserName ?? 'Dr. Sarah Connor',
                            style: theme.textTheme.headlineLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.secondaryLight,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.medical_services_rounded,
                          color: AppTheme.secondary,
                          size: 26,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Metrics Cards
                  GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.95,
                    children: [
                      InkWell(
                        onTap: () {
                          if (onTabSelect != null) onTabSelect!(1);
                        },
                        child: _buildMetricCard(
                          context,
                          title: 'Total\nPatients',
                          value: '$totalPatients',
                          icon: Icons.people_outline_rounded,
                          color: AppTheme.primary,
                          bgColor: AppTheme.primaryLight,
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          if (onTabSelect != null) onTabSelect!(2);
                        },
                        child: _buildMetricCard(
                          context,
                          title: 'Today\'s\nVisits',
                          value: '${todayAppointments.length}',
                          icon: Icons.today_outlined,
                          color: AppTheme.secondary,
                          bgColor: AppTheme.secondaryLight,
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          if (onTabSelect != null) onTabSelect!(2);
                        },
                        child: _buildMetricCard(
                          context,
                          title: 'Online\nCalls',
                          value: '${onlineConsultations.length}',
                          icon: Icons.video_call_outlined,
                          color: AppTheme.sleep,
                          bgColor: const Color(0xFFF3E8FF),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // Quick Actions Section
                  Text(
                    'Quick Actions',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildQuickActionsGrid(context),
                  _buildTodayVirtualConsultations(context, todayAppointments, authService.currentUserName ?? 'Dr. Sarah Connor'),
                  const SizedBox(height: 28),

                  // Pending Requests Preview
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Pending Consultations (${requests.length})',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (requests.isNotEmpty)
                        const Text(
                          'Swipe to check requests tab',
                          style: TextStyle(fontSize: 11, color: AppTheme.textLight),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (requests.isEmpty)
                    CustomCard(
                      child: Container(
                        width: double.infinity,
                        alignment: Alignment.center,
                        child: const Column(
                          children: [
                            Icon(Icons.assignment_turned_in_outlined, color: AppTheme.textLight, size: 36),
                            SizedBox(height: 8),
                            Text(
                              'All caught up!',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textDark,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'No pending patient session requests.',
                              style: TextStyle(color: AppTheme.textLight, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: requests.take(2).length,
                      itemBuilder: (context, index) {
                        final req = requests[index];
                        final formattedDate = "${req.date.day}/${req.date.month}/${req.date.year}";

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: CustomCard(
                            onTap: () {
                              if (onTabSelect != null) onTabSelect!(2); // Switch to requests tab
                            },
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 20,
                                  backgroundColor: AppTheme.secondaryLight,
                                  child: Text(
                                    req.patientName.substring(0, 1),
                                    style: const TextStyle(
                                      color: AppTheme.secondary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        req.patientName,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: AppTheme.textDark,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '$formattedDate • ${req.timeSlot} • ${req.mode}',
                                        style: const TextStyle(
                                          color: AppTheme.textLight,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.arrow_forward_ios_rounded, color: AppTheme.textLight, size: 14),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildMetricCard(
    BuildContext context, {
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: AppTheme.border),
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 18),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textLight,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsGrid(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 2.1,
      children: [
        _buildActionTile(
          context,
          icon: Icons.calendar_month_rounded,
          title: 'Weekly Schedule',
          color: AppTheme.primary,
          onTap: () {
            if (onTabSelect != null) onTabSelect!(2); // Switch to requests/schedule tab
          },
        ),
        _buildActionTile(
          context,
          icon: Icons.videocam_rounded,
          title: 'Start Consultation',
          color: AppTheme.secondary,
          onTap: () {
            final authService = AuthService();
            final doctorId = authService.currentUserId ?? 'doc_1';
            final doctorName = authService.currentUserName ?? 'Dr. Sarah Connor';
            final roomId = "${doctorId}_pat_1_appt_1"; // Mock doctorId_patientId_appointmentId format
            Navigator.pushNamed(context, '/video_call', arguments: {
              'roomId': roomId,
              'userName': doctorName,
            });
          },
        ),
        _buildActionTile(
          context,
          icon: Icons.assignment_rounded,
          title: 'Write Prescription',
          color: AppTheme.steps,
          onTap: () => _showPrescriptionSheet(context),
        ),
        _buildActionTile(
          context,
          icon: Icons.settings_suggest_rounded,
          title: 'Consult Reports',
          color: AppTheme.sleep,
          onTap: () {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Clinical Statistics'),
                content: const Text('This reports tool synthesizes smartwatch historical alerts. (Mock functionality)'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildActionTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return CustomCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppTheme.textDark,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  void _showPrescriptionSheet(BuildContext context) {
    final patients = MockDataService().getPatients();
    String selectedPatientId = patients.first.id;
    final noteController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 20,
                right: 20,
                top: 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Write Digital Prescription',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                  ),
                  const SizedBox(height: 16),
                  const Text('Select Patient', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: selectedPatientId,
                    decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                    items: patients.map((p) {
                      return DropdownMenuItem(
                        value: p.id,
                        child: Text('${p.name} (Age ${p.age})'),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setModalState(() {
                          selectedPatientId = val;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text('Prescription Details (e.g. Meds, Dosage)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: noteController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'Enter medicine name, dosage, frequency...',
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () {
                        final patName = patients.firstWhere((p) => p.id == selectedPatientId).name;
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Prescription successfully synced to $patName\'s smartwatch!'),
                            backgroundColor: AppTheme.secondary,
                          ),
                        );
                      },
                      child: const Text('Send to Smartwatch'),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildTodayVirtualConsultations(
    BuildContext context,
    List<Appointment> todayAppointments,
    String doctorName,
  ) {
    final theme = Theme.of(context);
    final todayOnline = todayAppointments.where((appt) => appt.mode == 'Online' && appt.status == 'Upcoming').toList();

    if (todayOnline.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Today's Virtual Consultations",
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: todayOnline.length,
          itemBuilder: (context, index) {
            final appt = todayOnline[index];
            final roomId = "${appt.doctorId}_${appt.patientId}_${appt.id}";

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: CustomCard(
                borderSide: const BorderSide(color: AppTheme.secondaryLight, width: 1.5),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: AppTheme.primaryLight,
                      child: Text(
                        appt.patientName.substring(0, 1),
                        style: const TextStyle(
                          color: AppTheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            appt.patientName,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: AppTheme.textDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Time: ${appt.timeSlot}',
                            style: const TextStyle(
                              color: AppTheme.textLight,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.secondary,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pushNamed(context, '/video_call', arguments: {
                          'roomId': roomId,
                          'userName': doctorName,
                        });
                      },
                      child: const Text(
                        'Start Consultation',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
