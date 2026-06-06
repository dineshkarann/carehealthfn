import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/mock_data_service.dart';
import '../../utils/theme.dart';
import '../../widgets/custom_card.dart';

class PatientProfileScreen extends StatelessWidget {
  const PatientProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authService = AuthService();
    final patientId = authService.currentUserId ?? 'pat_1';
    final patient = MockDataService().getPatientById(patientId) ?? MockDataService().getPatients().first;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('My Health Profile'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Patient Bio Card
              CustomCard(
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundImage: NetworkImage(patient.avatarUrl),
                      backgroundColor: AppTheme.primaryLight,
                      child: patient.avatarUrl.isEmpty
                          ? const Icon(Icons.person, size: 36, color: AppTheme.primary)
                          : null,
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            patient.name,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            patient.email,
                            style: const TextStyle(
                              color: AppTheme.textLight,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              _buildInfoChip('Age: ${patient.age}'),
                              const SizedBox(width: 8),
                              _buildInfoChip(patient.gender),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Smartwatch Device Section
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Connected Wearables',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              CustomCard(
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.secondaryLight,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.watch_rounded,
                            color: AppTheme.secondary,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'HealthWatch Active Pro v2',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textDark,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'MAC: 4A:8D:11:FE:09:44',
                                style: TextStyle(
                                  color: AppTheme.textLight,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE2F8F0),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'Connected',
                            style: TextStyle(
                              color: AppTheme.secondary,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 16),
                    _buildDeviceStatusRow(
                      icon: Icons.battery_charging_full_rounded,
                      title: 'Battery Level',
                      value: '84%',
                      color: AppTheme.secondary,
                    ),
                    const SizedBox(height: 12),
                    _buildDeviceStatusRow(
                      icon: Icons.sync_rounded,
                      title: 'Last Synchronized',
                      value: 'Just now',
                      color: AppTheme.primary,
                    ),
                    const SizedBox(height: 12),
                    _buildDeviceStatusRow(
                      icon: Icons.bluetooth_audio_rounded,
                      title: 'Signal Strength (RSSI)',
                      value: 'Excellent (-54 dBm)',
                      color: Colors.blue,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // General Options
              CustomCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _buildMenuTile(
                      icon: Icons.notifications_none_rounded,
                      title: 'Notification Settings',
                      onTap: () => _showNotificationDialog(context),
                    ),
                    const Divider(height: 1),
                    _buildMenuTile(
                      icon: Icons.security_rounded,
                      title: 'Privacy & Permissions',
                      onTap: () => _showPrivacyDialog(context),
                    ),
                    const Divider(height: 1),
                    _buildMenuTile(
                      icon: Icons.help_outline_rounded,
                      title: 'Help Center & Guides',
                      onTap: () => _showHelpDialog(context),
                    ),
                  ],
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
                  label: const Text('Sign Out of Account'),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.primaryLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: AppTheme.primary,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildDeviceStatusRow({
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

  Widget _buildMenuTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.textLight),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppTheme.textDark,
        ),
      ),
      trailing: const Icon(Icons.chevron_right_rounded, color: AppTheme.textLight),
      onTap: onTap,
    );
  }

  void _showNotificationDialog(BuildContext context) {
    bool heartAlerts = true;
    bool spo2Alerts = true;
    bool stepReminders = false;
    bool sleepReminders = true;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Notification Settings'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SwitchListTile(
                    title: const Text('Heart Rate Alerts', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    subtitle: const Text('Notify when heart rate spikes or drops', style: TextStyle(fontSize: 11)),
                    value: heartAlerts,
                    onChanged: (val) {
                      setDialogState(() {
                        heartAlerts = val;
                      });
                    },
                  ),
                  SwitchListTile(
                    title: const Text('SpO2 Vitals Alerts', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    subtitle: const Text('Notify if blood oxygen drops below 95%', style: TextStyle(fontSize: 11)),
                    value: spo2Alerts,
                    onChanged: (val) {
                      setDialogState(() {
                        spo2Alerts = val;
                      });
                    },
                  ),
                  SwitchListTile(
                    title: const Text('Step Count Goals', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    subtitle: const Text('Notify about daily progress reminders', style: TextStyle(fontSize: 11)),
                    value: stepReminders,
                    onChanged: (val) {
                      setDialogState(() {
                        stepReminders = val;
                      });
                    },
                  ),
                  SwitchListTile(
                    title: const Text('Sleep Goal Alerts', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    subtitle: const Text('Gentle nudge to log sleep or rest', style: TextStyle(fontSize: 11)),
                    value: sleepReminders,
                    onChanged: (val) {
                      setDialogState(() {
                        sleepReminders = val;
                      });
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Notification settings updated successfully!')),
                    );
                  },
                  child: const Text('Save Changes'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showPrivacyDialog(BuildContext context) {
    bool shareVitals = true;
    bool syncBackground = true;
    bool locationSync = false;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Privacy & Permissions'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SwitchListTile(
                    title: const Text('Share Vitals with Doctors', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    subtitle: const Text('Allow registered clinicians to view live logs', style: TextStyle(fontSize: 11)),
                    value: shareVitals,
                    onChanged: (val) {
                      setDialogState(() {
                        shareVitals = val;
                      });
                    },
                  ),
                  SwitchListTile(
                    title: const Text('Smartwatch Background Sync', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    subtitle: const Text('Allow Bluetooth sync when app is closed', style: TextStyle(fontSize: 11)),
                    value: syncBackground,
                    onChanged: (val) {
                      setDialogState(() {
                        syncBackground = val;
                      });
                    },
                  ),
                  SwitchListTile(
                    title: const Text('Location Services Sync', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                    subtitle: const Text('Required for accurate fitness step GPS tracking', style: TextStyle(fontSize: 11)),
                    value: locationSync,
                    onChanged: (val) {
                      setDialogState(() {
                        locationSync = val;
                      });
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Privacy settings updated successfully!')),
                    );
                  },
                  child: const Text('Save Permissions'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Smartwatch Troubleshooting Guide'),
          content: const SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('1. Smartwatch Not Syncing?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                SizedBox(height: 4),
                Text('Ensure Bluetooth is enabled on your phone and the smartwatch device is within 10 feet.', style: TextStyle(fontSize: 12, color: AppTheme.textLight)),
                SizedBox(height: 12),
                Text('2. Reset Connection', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                SizedBox(height: 4),
                Text('Go to Bluetooth settings, "Forget" the device, restart the app and tap "Sync" on home screen.', style: TextStyle(fontSize: 12, color: AppTheme.textLight)),
                SizedBox(height: 12),
                Text('3. Enable Permissions', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                SizedBox(height: 4),
                Text('Verify that Bluetooth and Background Synchronization are enabled in the Privacy tab.', style: TextStyle(fontSize: 12, color: AppTheme.textLight)),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Got It'),
            ),
          ],
        );
      },
    );
  }
}
