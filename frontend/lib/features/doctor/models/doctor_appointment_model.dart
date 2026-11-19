class DoctorAppointmentModel {
  final String id;
  final String patientName;
  final String patientEmail;
  final DateTime startTime;
  final DateTime endTime;
  final String status;
  final String paymentStatus;
  final double consultationFee;
  final bool hasPrescription;

  const DoctorAppointmentModel({
    required this.id,
    required this.patientName,
    required this.patientEmail,
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.paymentStatus,
    required this.consultationFee,
    required this.hasPrescription,
  });

  factory DoctorAppointmentModel.fromJson(Map<String, dynamic> json) {
    final patient = json['patientId'] is Map
        ? Map<String, dynamic>.from(json['patientId'] as Map)
        : <String, dynamic>{};

    final availability = json['availabilityId'] is Map
        ? Map<String, dynamic>.from(json['availabilityId'] as Map)
        : <String, dynamic>{};

    return DoctorAppointmentModel(
      id: json['_id']?.toString() ?? '',
      patientName: patient['name']?.toString() ?? 'Unknown patient',
      patientEmail: patient['email']?.toString() ?? '',
      startTime: DateTime.parse(availability['startTime'].toString()).toLocal(),
      endTime: DateTime.parse(availability['endTime'].toString()).toLocal(),
      status: json['status']?.toString() ?? 'Confirmed',
      paymentStatus: json['paymentStatus']?.toString() ?? 'Pending',
      consultationFee: (json['consultationFee'] as num?)?.toDouble() ?? 0,
      hasPrescription: json['hasPrescription'] == true,
    );
  }
}
