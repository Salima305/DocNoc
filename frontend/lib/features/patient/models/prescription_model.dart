class PrescriptionMedicine {
  final String name;
  final String dosage;
  final String frequency;
  final String duration;
  final String instructions;

  const PrescriptionMedicine({
    required this.name,
    required this.dosage,
    required this.frequency,
    required this.duration,
    required this.instructions,
  });

  factory PrescriptionMedicine.fromJson(Map<String, dynamic> json) {
    return PrescriptionMedicine(
      name: json['name']?.toString() ?? '',
      dosage: json['dosage']?.toString() ?? '',
      frequency: json['frequency']?.toString() ?? '',
      duration: json['duration']?.toString() ?? '',
      instructions: json['instructions']?.toString() ?? '',
    );
  }
}

class PrescriptionModel {
  final String id;
  final String appointmentId;
  final String doctorName;
  final String doctorEmail;
  final String diagnosis;
  final List<PrescriptionMedicine> medicines;
  final String instructions;
  final DateTime createdAt;

  const PrescriptionModel({
    required this.id,
    required this.appointmentId,
    required this.doctorName,
    required this.doctorEmail,
    required this.diagnosis,
    required this.medicines,
    required this.instructions,
    required this.createdAt,
  });

  factory PrescriptionModel.fromJson(Map<String, dynamic> json) {
    final doctor = json['doctorId'] is Map
        ? Map<String, dynamic>.from(json['doctorId'] as Map)
        : <String, dynamic>{};

    final appointment = json['appointmentId'] is Map
        ? Map<String, dynamic>.from(json['appointmentId'] as Map)
        : <String, dynamic>{};

    final medicinesJson = json['medicines'] as List<dynamic>? ?? [];

    return PrescriptionModel(
      id: json['_id']?.toString() ?? '',
      appointmentId:
          appointment['_id']?.toString() ??
          json['appointmentId']?.toString() ??
          '',
      doctorName: doctor['name']?.toString() ?? 'Unknown doctor',
      doctorEmail: doctor['email']?.toString() ?? '',
      diagnosis: json['diagnosis']?.toString() ?? '',
      medicines: medicinesJson.map((medicine) {
        return PrescriptionMedicine.fromJson(
          Map<String, dynamic>.from(medicine as Map),
        );
      }).toList(),
      instructions: json['instructions']?.toString() ?? '',
      createdAt: DateTime.parse(json['createdAt'].toString()).toLocal(),
    );
  }
}
