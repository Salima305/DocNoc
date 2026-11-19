class AvailabilityModel {
  final String id;
  final String doctorId;
  final DateTime startTime;
  final DateTime endTime;
  final String status;

  const AvailabilityModel({
    required this.id,
    required this.doctorId,
    required this.startTime,
    required this.endTime,
    required this.status,
  });

  factory AvailabilityModel.fromJson(Map<String, dynamic> json) {
    return AvailabilityModel(
      id: json['_id']?.toString() ?? '',
      doctorId: json['doctorId']?.toString() ?? '',
      startTime: DateTime.parse(json['startTime'].toString()).toLocal(),
      endTime: DateTime.parse(json['endTime'].toString()).toLocal(),
      status: json['status']?.toString() ?? 'Available',
    );
  }
}
