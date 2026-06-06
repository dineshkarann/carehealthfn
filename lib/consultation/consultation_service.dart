import 'package:flutter/foundation.dart';
import 'package:jitsi_meet_flutter_sdk/jitsi_meet_flutter_sdk.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/consultation_model.dart';

class ConsultationService {
  // Singleton instance
  static final ConsultationService _instance = ConsultationService._internal();
  factory ConsultationService() => _instance;

  final JitsiMeet _jitsiMeet = JitsiMeet();
  final List<ConsultationModel> _mockConsultations = [];

  ConsultationService._internal() {
    initialize();
  }

  /// Initialize Jitsi SDK configs.
  void initialize() {
    // Currently, no explicit initialization is required by the SDK.
    // This method remains here to accommodate global initialization or event listners in the future.
  }

  /// Join a Jitsi Meet video consultation room.
  /// Configures audio enabled, video enabled, and disables the unsafe room warning.
  Future<void> joinMeeting({
    required String roomId,
    required String userName,
  }) async {
    // 5. Runtime permission handling before joining
    final cameraStatus = await Permission.camera.request();
    final microphoneStatus = await Permission.microphone.request();

    // 7. Add debug logs for room id, camera, and microphone permission status
    debugPrint('Room ID: $roomId');
    debugPrint('Camera permission status: $cameraStatus');
    debugPrint('Microphone permission status: $microphoneStatus');

    final options = JitsiMeetConferenceOptions(
      room: roomId,
      configOverrides: {
        "startWithAudioMuted": false,
        "startWithVideoMuted": false,
        "prejoinPageEnabled": false,
      },
      featureFlags: {
        "prejoinpage.enabled": false,
      },
      userInfo: JitsiMeetUserInfo(
        displayName: userName,
      ),
    );

    // 8. Event listeners for tracking connections and remote video stream status
    final listener = JitsiMeetEventListener(
      conferenceJoined: (url) {
        debugPrint("Conference Connected: joined conference at $url");
      },
      conferenceTerminated: (url, error) {
        debugPrint("Conference Terminated: left conference at $url, error: $error");
      },
      conferenceWillJoin: (url) {
        debugPrint("Conference Will Join: joining conference at $url");
      },
      participantJoined: (email, name, role, participantId) {
        debugPrint("Participant Joined: name=$name, id=$participantId, role=$role, email=$email");
      },
      participantLeft: (participantId) {
        debugPrint("Participant Left: id=$participantId");
      },
      audioMutedChanged: (muted) {
        debugPrint("Local Audio Muted Changed: isMuted=$muted");
      },
      videoMutedChanged: (muted) {
        debugPrint("Local Video Muted Changed: isMuted=$muted");
      },
    );

    // 6. Add crash debugging try-catch block around native SDK call
    try {
      await _jitsiMeet.join(options, listener);
    } catch (e, stackTrace) {
      debugPrint('[JitsiMeet] Exception occurred inside joinMeeting: $e');
      debugPrint('[JitsiMeet] Stack trace: $stackTrace');
      rethrow;
    }

  }

  // Scalable Firestore mock operations

  Future<ConsultationModel> createConsultation({
    required String doctorId,
    required String patientId,
    required String appointmentId,
  }) async {
    final roomId = "${doctorId}_${patientId}_$appointmentId";
    final consultation = ConsultationModel(
      roomId: roomId,
      doctorId: doctorId,
      patientId: patientId,
      appointmentId: appointmentId,
      status: 'active',
    );
    _mockConsultations.add(consultation);
    return consultation;
  }

  Future<ConsultationModel?> getConsultationByRoomId(String roomId) async {
    try {
      return _mockConsultations.firstWhere((c) => c.roomId == roomId);
    } catch (_) {
      return null;
    }
  }

  Future<ConsultationModel?> getConsultationForAppointment(String appointmentId) async {
    try {
      return _mockConsultations.firstWhere((c) => c.appointmentId == appointmentId);
    } catch (_) {
      return null;
    }
  }
}
