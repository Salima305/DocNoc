class PatientAppointmentModel {
  final String id;
  final String doctorName;
  final String doctorEmail;
  final DateTime startTime;
  final DateTime endTime;
  final String status;
  final String paymentStatus;
  final double consultationFee;

  const PatientAppointmentModel({
    required this.id,
    required this.doctorName,
    required this.doctorEmail,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.paymentStatus,
    required this.consultationFee,
  });

  factory PatientAppointmentModel.fromJson(Map<String, dynamic> json) {
    final doctor = json['doctorId'] is Map
        ? Map<String, dynamic>.from(json['doctorId'] as Map)
        : <String, dynamic>{};

    final availability = json['availabilityId'] is Map
        ? Map<String, dynamic>.from(json['availabilityId'] as Map)
        : <String, dynamic>{};

    return PatientAppointmentModel(
      id: json['_id']?.toString() ?? '',
      doctorName: doctor['name']?.toString() ?? 'Unknown doctor',
      doctorEmail: doctor['email']?.toString() ?? '',
      startTime: DateTime.parse(availability['startTime'].toString()).toLocal(),
      endTime: DateTime.parse(availability['endTime'].toString()).toLocal(),
      status: json['status']?.toString() ?? 'Unknown',
      paymentStatus: json['paymentStatus']?.toString() ?? 'Unknown',
      consultationFee: (json['consultationFee'] as num?)?.toDouble() ?? 0,
    );
  }
}
