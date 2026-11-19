class DoctorModel {
  final String id;
  final String userId;
  final String name;
  final String specialty;
  final String qualification;
  final int experienceYears;
  final double consultationFee;
  final int appointmentDurationMinutes;
  final String clinicName;
  final String clinicAddress;
  final String bio;

  const DoctorModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.specialty,
    required this.qualification,
    required this.experienceYears,
    required this.consultationFee,
    required this.appointmentDurationMinutes,
    required this.clinicName,
    required this.clinicAddress,
    required this.bio,
  });

  factory DoctorModel.fromJson(Map<String, dynamic> json) {
    final user = json['userId'] is Map
        ? Map<String, dynamic>.from(json['userId'] as Map)
        : <String, dynamic>{};

    final specialtyData = json['specialtyId'] is Map
        ? Map<String, dynamic>.from(json['specialtyId'] as Map)
        : <String, dynamic>{};

    return DoctorModel(
      id: json['_id']?.toString() ?? '',
      userId: user['_id']?.toString() ?? '',
      name: user['name']?.toString() ?? 'Doctor',
      specialty:
          specialtyData['name']?.toString() ??
          json['specialty']?.toString() ??
          'General',
      qualification: json['qualification']?.toString() ?? '',
      experienceYears: (json['experienceYears'] as num?)?.toInt() ?? 0,
      consultationFee: (json['consultationFee'] as num?)?.toDouble() ?? 0.0,
      appointmentDurationMinutes:
          (json['appointmentDurationMinutes'] as num?)?.toInt() ?? 15,
      clinicName: json['clinicName']?.toString() ?? '',
      clinicAddress: json['clinicAddress']?.toString() ?? '',
      bio: json['bio']?.toString() ?? '',
    );
  }
}
