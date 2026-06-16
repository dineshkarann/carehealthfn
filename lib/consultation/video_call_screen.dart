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


    return Scaffold(
      backgroundColor: AppTheme.primary,
      appBar: AppBar(
        title: const Text('Secure Consultation'),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: AppTheme.secondary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.videocam_rounded,
                  color: AppTheme.secondary,
                  size: 40,
                ),
              ),
              const SizedBox(height: 28),
              
              const Text(
                'Secure Consultation',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: 'Poppins',
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Connect securely with your provider via high-definition video.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF94A3B8), // Slate 400
                  height: 1.4,
                  fontFamily: 'Poppins',
                ),
              ),
              const SizedBox(height: 36),

              // Room Detail Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B), // Slate 800
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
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
                    const Divider(height: 24, color: Color(0xFF334155)),
                    _buildDetailRow(
                      context,
                      label: 'Display Name',
                      value: resolvedUserName,
                      icon: Icons.person_outline_rounded,
                    ),
                    const Divider(height: 24, color: Color(0xFF334155)),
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
                    backgroundColor: AppTheme.secondary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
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

                    debugPrint('[VideoCallScreen] joining roomId=$resolvedRoomId userName=$resolvedUserName');

                    try {
                      await ConsultationService().joinMeeting(
                        roomId: resolvedRoomId,
                        userName: resolvedUserName,
                      );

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
                      fontFamily: 'Poppins',
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              
              // Device check guidelines
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.lock_outline, size: 14, color: Color(0xFF94A3B8)),
                  SizedBox(width: 6),
                  Text(
                    'End-to-end encrypted consultation',
                    style: TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 11,
                      fontFamily: 'Poppins',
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
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B), // Slate 800
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppTheme.secondary, size: 20),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF94A3B8), // Slate 400
                  fontWeight: FontWeight.w500,
                  fontSize: 12,
                  fontFamily: 'Poppins',
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value.isEmpty ? 'Not specified' : value,
                style: TextStyle(
                  color: valueColor ?? Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  fontFamily: 'Poppins',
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
