class ReviewModel {
  final String id;
  final String appointmentId;
  final String doctorName;
  final String patientName;
  final int rating;
  final String comment;
  final DateTime createdAt;

  const ReviewModel({
    required this.id,
    required this.appointmentId,
    required this.doctorName,
    required this.patientName,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    final doctor = json['doctorId'] is Map
        ? Map<String, dynamic>.from(json['doctorId'] as Map)
        : <String, dynamic>{};

    final patient = json['patientId'] is Map
        ? Map<String, dynamic>.from(json['patientId'] as Map)
        : <String, dynamic>{};

    final appointment = json['appointmentId'] is Map
        ? Map<String, dynamic>.from(json['appointmentId'] as Map)
        : <String, dynamic>{};

    return ReviewModel(
      id: json['_id']?.toString() ?? '',
      appointmentId:
          appointment['_id']?.toString() ??
          json['appointmentId']?.toString() ??
          '',
      doctorName: doctor['name']?.toString() ?? 'Unknown doctor',
      patientName: patient['name']?.toString() ?? '',
      rating: (json['rating'] as num?)?.toInt() ?? 0,
      comment: json['comment']?.toString() ?? '',
      createdAt: DateTime.parse(json['createdAt'].toString()).toLocal(),
    );
  }
}
