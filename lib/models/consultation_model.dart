class ConsultationModel {
  final String roomId;
  final String doctorId;
  final String patientId;
  final String appointmentId;
  final String status;

  const ConsultationModel({
    required this.roomId,
    required this.doctorId,
    required this.patientId,
    required this.appointmentId,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'roomId': roomId,
      'doctorId': doctorId,
      'patientId': patientId,
      'appointmentId': appointmentId,
      'status': status,
    };
  }

  factory ConsultationModel.fromMap(Map<String, dynamic> map) {
    return ConsultationModel(
      roomId: map['roomId'] as String,
      doctorId: map['doctorId'] as String,
      patientId: map['patientId'] as String,
      appointmentId: map['appointmentId'] as String,
      status: map['status'] as String,
    );
  }
}
