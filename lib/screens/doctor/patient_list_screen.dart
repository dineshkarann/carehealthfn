import 'package:flutter/material.dart';
import '../../models/patient.dart';
import '../../services/auth_service.dart';
import '../../services/mock_data_service.dart';
import '../../utils/theme.dart';
import '../../widgets/custom_card.dart';
import 'patient_health_details_screen.dart';

class DoctorPatientsScreen extends StatelessWidget {
  const DoctorPatientsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authService = AuthService();
    final doctorId = authService.currentUserId ?? 'doc_1';
    final patients = MockDataService().getPatientsForDoctor(doctorId);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('My Patients Directory'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Patient Registry',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Monitor synced smartwatch data and vital alerts.',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            Expanded(
              child: patients.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.people_outline_rounded, size: 52, color: AppTheme.textLight),
                          const SizedBox(height: 12),
                          Text(
                            'No patients registered',
                            style: theme.textTheme.titleMedium?.copyWith(color: AppTheme.textLight),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: patients.length,
                      itemBuilder: (context, index) {
                        final patient = patients[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _buildPatientCard(context, patient),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPatientCard(BuildContext context, Patient patient) {
    return CustomCard(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PatientHealthDetailsScreen(patientId: patient.id),
          ),
        );
      },
      child: Row(
        children: [
          // Patient Avatar
          CircleAvatar(
            radius: 28,
            backgroundImage: NetworkImage(patient.avatarUrl),
            backgroundColor: AppTheme.primaryLight,
            child: patient.avatarUrl.isEmpty
                ? const Icon(Icons.person, color: AppTheme.primary)
                : null,
          ),
          const SizedBox(width: 16),
          // Patient Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  patient.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${patient.gender} • ${patient.age} yrs',
                  style: const TextStyle(
                    color: AppTheme.textLight,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 10),
                // Smartwatch quick telemetry icons
                Row(
                  children: [
                    _buildTelemetryIndicator(
                      icon: Icons.favorite_rounded,
                      value: '${patient.heartRate} bpm',
                      color: AppTheme.heartRate,
                    ),
                    const SizedBox(width: 14),
                    _buildTelemetryIndicator(
                      icon: Icons.opacity_rounded,
                      value: '${patient.spO2}% SpO2',
                      color: AppTheme.spO2,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppTheme.textLight,
          ),
        ],
      ),
    );
  }

  Widget _buildTelemetryIndicator({
    required IconData icon,
    required String value,
    required Color color,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 14),
        const SizedBox(width: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppTheme.textDark,
          ),
        ),
      ],
    );
  }
}
