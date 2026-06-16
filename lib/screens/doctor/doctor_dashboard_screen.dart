import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/mock_data_service.dart';
import '../../utils/theme.dart';
import '../../widgets/custom_card.dart';
import '../../utils/avatar_utils.dart';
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
                  appt.status == 'accepted';
            }).toList();

            final onlineConsultations = appointments.where((appt) {
              return appt.mode == 'Online' && appt.status == 'accepted';
            }).toList();

            final requests = appointments.where((appt) => appt.status == 'pending').toList();

            final double screenWidth = MediaQuery.of(context).size.width;
            final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
            final double childAspectRatio = isLandscape ? 1.45 : (screenWidth < 360 ? 0.82 : 0.95);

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
                            authService.currentUserName ?? 'Dr. Ramkumar',
                            style: theme.textTheme.headlineLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: const BoxDecoration(
                          color: AppTheme.secondaryLight,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.medical_services_rounded,
                          color: AppTheme.secondary,
                          size: 24,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Redesigned Analytics Metric Cards
                  Text(
                    'Clinical Overview',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: childAspectRatio,
                    children: [
                      _buildMetricCard(
                        context,
                        title: 'Total\nPatients',
                        value: '$totalPatients',
                        icon: Icons.people_outline_rounded,
                        color: AppTheme.primary,
                        bgColor: AppTheme.primaryLight,
                        onTap: () {
                          if (onTabSelect != null) onTabSelect!(1);
                        },
                      ),
                      _buildMetricCard(
                        context,
                        title: 'Today\'s\nVisits',
                        value: '${todayAppointments.length}',
                        icon: Icons.today_outlined,
                        color: AppTheme.secondary,
                        bgColor: AppTheme.secondaryLight,
                        onTap: () {
                          if (onTabSelect != null) onTabSelect!(2);
                        },
                      ),
                      _buildMetricCard(
                        context,
                        title: 'Online\nCalls',
                        value: '${onlineConsultations.length}',
                        icon: Icons.video_call_outlined,
                        color: AppTheme.sleep,
                        bgColor: const Color(0xFFEFF6FF),
                        onTap: () {
                          if (onTabSelect != null) onTabSelect!(2);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Today's Schedule Timeline UI
                  _buildTimelineUI(context, todayAppointments, authService.currentUserName ?? 'Dr. Ramkumar'),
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
                          'Swipe to requests tab',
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
                                 AvatarUtils.buildInitialsAvatar(name: req.patientName, radius: 20),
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
    required VoidCallback onTap,
  }) {
    return Container(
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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: bgColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 16),
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          value,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textDark,
                          ),
                        ),
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.textLight,
                            height: 1.1,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimelineUI(
    BuildContext context,
    List<Appointment> todayAppointments,
    String doctorName,
  ) {
    final theme = Theme.of(context);
    
    // Sort appointments: 10:00 AM, 11:30 AM, 02:00 PM
    final sortedAppts = List<Appointment>.from(todayAppointments);
    sortedAppts.sort((a, b) {
      return _parseTimeSlot(a.timeSlot).compareTo(_parseTimeSlot(b.timeSlot));
    });

    if (sortedAppts.isEmpty) {
      return CustomCard(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 24),
          alignment: Alignment.center,
          child: const Column(
            children: [
              Icon(Icons.calendar_month_rounded, color: AppTheme.textLight, size: 40),
              SizedBox(height: 12),
              Text(
                'No visits scheduled today',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Today's Schedule",
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppTheme.textDark,
          ),
        ),
        const SizedBox(height: 16),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: sortedAppts.length,
          itemBuilder: (context, index) {
            final appt = sortedAppts[index];
            final isLast = index == sortedAppts.length - 1;
            
            // Format time display: "10:00 AM" -> "10 AM", "02:00 PM" -> "2 PM"
            String timeDisplay = appt.timeSlot;
            if (timeDisplay == "10:00 AM") timeDisplay = "10 AM";
            if (timeDisplay == "11:30 AM") timeDisplay = "11:30 AM";
            if (timeDisplay == "02:00 PM") timeDisplay = "2 PM";

            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Time Label
                  SizedBox(
                    width: 72,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        timeDisplay,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textDark,
                        ),
                      ),
                    ),
                  ),
                  // Timeline line & node
                  Column(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: AppTheme.secondary,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.secondary.withValues(alpha: 0.3),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Container(
                          width: 2,
                          color: isLast ? Colors.transparent : AppTheme.border,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  // Timeline Card
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.02),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            AvatarUtils.buildInitialsAvatar(name: appt.patientName, radius: 18),
                            const SizedBox(width: 12),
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
                                    appt.mode,
                                    style: const TextStyle(
                                      color: AppTheme.textLight,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (appt.mode == 'Online')
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.secondary,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  elevation: 0,
                                ),
                                onPressed: () {
                                  final roomId = "${appt.doctorId}_${appt.patientId}_${appt.id}";
                                  Navigator.pushNamed(context, '/video_call', arguments: {
                                    'roomId': roomId,
                                    'userName': doctorName,
                                  });
                                },
                                child: const Text(
                                  'Join',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  int _parseTimeSlot(String slot) {
    if (slot.contains("09:00")) return 900;
    if (slot.contains("10:00")) return 1000;
    if (slot.contains("10:30")) return 1030;
    if (slot.contains("11:00")) return 1100;
    if (slot.contains("11:30")) return 1130;
    if (slot.contains("01:30")) return 1330;
    if (slot.contains("02:00")) return 1400;
    if (slot.contains("03:00")) return 1500;
    if (slot.contains("04:30")) return 1630;
    return 2400;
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
            if (onTabSelect != null) onTabSelect!(2); // Switch to schedule tab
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
            final doctorName = authService.currentUserName ?? 'Dr. Ramkumar';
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
              color: color.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 20),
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
}
