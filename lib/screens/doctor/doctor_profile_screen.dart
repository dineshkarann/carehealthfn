import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/mock_data_service.dart';
import '../../utils/theme.dart';
import '../../widgets/custom_card.dart';

class DoctorProfileScreen extends StatelessWidget {
  const DoctorProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authService = AuthService();
    final doctorId = authService.currentUserId ?? 'doc_1';
    final doctor = MockDataService().getDoctorById(doctorId) ?? MockDataService().getDoctors().first;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('My Clinical Profile'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Doctor Bio Card
              CustomCard(
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundImage: NetworkImage(doctor.imageUrl),
                      backgroundColor: AppTheme.secondaryLight,
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            doctor.name,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            doctor.specialization,
                            style: const TextStyle(
                              color: AppTheme.secondary,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            doctor.hospital,
                            style: const TextStyle(
                              color: AppTheme.textLight,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Clinic & Consultancy Details
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Clinical Practice',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              CustomCard(
                child: Column(
                  children: [
                    _buildPracticeStatusRow(
                      icon: Icons.work_history_rounded,
                      title: 'Professional Experience',
                      value: '${doctor.experienceYears} Years',
                      color: AppTheme.primary,
                    ),
                    const SizedBox(height: 12),
                    _buildPracticeStatusRow(
                      icon: Icons.monetization_on_rounded,
                      title: 'Consultation Fee',
                      value: '\$${doctor.consultationFee.toStringAsFixed(2)}',
                      color: AppTheme.secondary,
                    ),
                    const SizedBox(height: 12),
                    _buildPracticeStatusRow(
                      icon: Icons.star_rounded,
                      title: 'Clinical Rating',
                      value: '${doctor.rating} / 5.0',
                      color: Colors.amber,
                    ),
                    const SizedBox(height: 12),
                    _buildPracticeStatusRow(
                      icon: Icons.online_prediction_rounded,
                      title: 'Telemedicine Support',
                      value: doctor.isAvailableOnline ? 'Active (Online)' : 'Inactive (In-Clinic Only)',
                      color: doctor.isAvailableOnline ? AppTheme.secondary : AppTheme.textLight,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // About Doctor
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Professional Bio',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              CustomCard(
                child: Text(
                  doctor.about,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textLight,
                    height: 1.4,
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Logout Button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red, width: 1.5),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () {
                    authService.logout();
                    Navigator.pushReplacementNamed(context, '/login');
                  },
                  icon: const Icon(Icons.logout_rounded, size: 20),
                  label: const Text('Sign Out of Portal'),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPracticeStatusRow({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            color: AppTheme.textLight,
            fontSize: 13,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(
            color: AppTheme.textDark,
            fontWeight: FontWeight.bold,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}
