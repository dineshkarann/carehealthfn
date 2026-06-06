import 'package:flutter/material.dart';
import 'consultation_service.dart';
import '../utils/theme.dart';

class VideoCallScreen extends StatelessWidget {
  final String? roomId;
  final String? userName;

  const VideoCallScreen({
    super.key,
    this.roomId,
    this.userName,
  });

  @override
  Widget build(BuildContext context) {
    // Extract parameters from arguments if not passed to constructor directly
    String resolvedRoomId = roomId ?? '';
    String resolvedUserName = userName ?? '';

    if (resolvedRoomId.isEmpty || resolvedUserName.isEmpty) {
      final Map<String, dynamic>? args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null) {
        resolvedRoomId = args['roomId'] ?? resolvedRoomId;
        resolvedUserName = args['userName'] ?? resolvedUserName;
      }
    }

    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Consultation'),
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              // Stunning visual header or icon simulating virtual care
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppTheme.primaryLight,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppTheme.primary.withOpacity(0.2),
                    width: 4,
                  ),
                ),
                child: const Icon(
                  Icons.video_chat_rounded,
                  color: AppTheme.primary,
                  size: 48,
                ),
              ),
              const SizedBox(height: 28),
              
              Text(
                'Telehealth Session',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Connect securely with your provider via high-definition video.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textLight,
                ),
              ),
              const SizedBox(height: 36),

              // Room Detail Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.border),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.textDark.withOpacity(0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDetailRow(
                      context,
                      label: 'Meeting ID',
                      value: resolvedRoomId,
                      icon: Icons.vpn_key_outlined,
                    ),
                    const Divider(height: 24),
                    _buildDetailRow(
                      context,
                      label: 'Display Name',
                      value: resolvedUserName,
                      icon: Icons.person_outline_rounded,
                    ),
                    const Divider(height: 24),
                    _buildDetailRow(
                      context,
                      label: 'Status',
                      value: 'Ready to Connect',
                      icon: Icons.check_circle_outline_rounded,
                      valueColor: AppTheme.secondary,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),

              // Join consultation action button
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 2,
                    shadowColor: AppTheme.primary.withOpacity(0.3),
                  ),
                  onPressed: () async {
                    if (resolvedRoomId.isEmpty || resolvedUserName.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Missing Meeting Room ID or Display Name.'),
                          backgroundColor: Colors.red,
                        ),
                      );
                      return;
                    }

                    final messenger = ScaffoldMessenger.of(context);
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text('Joining: $resolvedRoomId as $resolvedUserName'),
                        backgroundColor: AppTheme.primary,
                        duration: const Duration(seconds: 2),
                      ),
                    );

                    // Useful for debugging WebRTC/join issues
                    debugPrint('[VideoCallScreen] joining roomId=$resolvedRoomId userName=$resolvedUserName');

                    try {
                      await ConsultationService().joinMeeting(
                        roomId: resolvedRoomId,
                        userName: resolvedUserName,
                      );

                      // join() should throw on failure in most cases; reaching here means no exception.
                      messenger.showSnackBar(
                        const SnackBar(
                          content: Text('Join requested. If camera/audio permissions are allowed, the call should start.'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    } catch (e) {
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text('Failed to join call: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.videocam_rounded, color: Colors.white),
                  label: const Text(
                    'Join Consultation',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              // Device check guidelines
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.lock_outline, size: 14, color: AppTheme.textLight),
                  const SizedBox(width: 6),
                  Text(
                    'End-to-end encrypted consultation',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.textLight,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context, {
    required String label,
    required String value,
    required IconData icon,
    Color? valueColor,
  }) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.background,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppTheme.primary, size: 20),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppTheme.textLight,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value.isEmpty ? 'Not specified' : value,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: valueColor ?? AppTheme.textDark,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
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
}
