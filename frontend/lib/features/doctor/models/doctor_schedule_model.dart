class WorkingPeriod {
  final int dayOfWeek;
  final String startTime;
  final String endTime;

  const WorkingPeriod({
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
  });

  Map<String, dynamic> toJson() {
    return {'dayOfWeek': dayOfWeek, 'startTime': startTime, 'endTime': endTime};
  }

  factory WorkingPeriod.fromJson(Map<String, dynamic> json) {
    return WorkingPeriod(
      dayOfWeek: (json['dayOfWeek'] as num).toInt(),
      startTime: json['startTime'] as String,
      endTime: json['endTime'] as String,
    );
  }
}

class DoctorScheduleModel {
  final String? id;
  final List<WorkingPeriod> weeklySchedule;
  final String timezone;
  final bool isActive;

  const DoctorScheduleModel({
    this.id,
    required this.weeklySchedule,
    this.timezone = 'Asia/Kolkata',
    this.isActive = true,
  });

  Map<String, dynamic> toRequestJson() {
    return {
      'weeklySchedule': weeklySchedule
          .map((period) => period.toJson())
          .toList(),
    };
  }

  factory DoctorScheduleModel.fromJson(Map<String, dynamic> json) {
    final scheduleJson = json['weeklySchedule'] as List<dynamic>? ?? [];

    return DoctorScheduleModel(
      id: json['_id']?.toString(),
      weeklySchedule: scheduleJson.map((item) {
        return WorkingPeriod.fromJson(Map<String, dynamic>.from(item as Map));
      }).toList(),
      timezone: json['timezone'] as String? ?? 'Asia/Kolkata',
      isActive: json['isActive'] as bool? ?? true,
    );
  }
}
