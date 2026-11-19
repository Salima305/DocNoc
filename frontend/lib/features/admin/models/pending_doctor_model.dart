class PendingDoctorModel {
  final String id;
  final String name;
  final String email;
  final String specialty;
  final String qualification;
  final String medicalLicenseNumber;
  final int experienceYears;
  final String clinicName;
  final String clinicAddress;
  final double consultationFee;
  final int appointmentDurationMinutes;
  final String bio;
  final String verificationStatus;

  const PendingDoctorModel({
    required this.id,
    required this.name,
    required this.email,
    required this.specialty,
    required this.qualification,
    required this.medicalLicenseNumber,
    required this.experienceYears,
    required this.clinicName,
    required this.clinicAddress,
    required this.consultationFee,
    required this.appointmentDurationMinutes,
    required this.bio,
    required this.verificationStatus,
  });

  factory PendingDoctorModel.fromJson(Map<String, dynamic> json) {
    final user = json['userId'] is Map
        ? Map<String, dynamic>.from(json['userId'] as Map)
        : <String, dynamic>{};

    return PendingDoctorModel(
      id: json['_id']?.toString() ?? '',
      name: user['name']?.toString() ?? 'Unknown doctor',
      email: user['email']?.toString() ?? '',
      specialty: json['specialty']?.toString() ?? '',
      qualification: json['qualification']?.toString() ?? '',
      medicalLicenseNumber: json['medicalLicenseNumber']?.toString() ?? '',
      experienceYears: (json['experienceYears'] as num?)?.toInt() ?? 0,
      clinicName: json['clinicName']?.toString() ?? '',
      clinicAddress: json['clinicAddress']?.toString() ?? '',
      consultationFee: (json['consultationFee'] as num?)?.toDouble() ?? 0,
      appointmentDurationMinutes:
          (json['appointmentDurationMinutes'] as num?)?.toInt() ?? 15,
      bio: json['bio']?.toString() ?? '',
      verificationStatus: json['verificationStatus']?.toString() ?? 'Pending',
    );
  }
}
