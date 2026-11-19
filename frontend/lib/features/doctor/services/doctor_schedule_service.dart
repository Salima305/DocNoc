import '../../../core/network/api_client.dart';
import '../models/doctor_schedule_model.dart';

class DoctorScheduleService {
  // Retrieve the logged-in doctor's weekly schedule.
  static Future<DoctorScheduleModel?> getSchedule() async {
    final response = await ApiClient.dio.get('/doctor/schedule');

    final responseData = Map<String, dynamic>.from(response.data);

    if (responseData['success'] != true) {
      throw Exception('Unable to retrieve doctor schedule.');
    }

    final scheduleData = responseData['data'];

    // A doctor may not have saved a schedule yet.
    if (scheduleData == null) {
      return null;
    }

    return DoctorScheduleModel.fromJson(
      Map<String, dynamic>.from(scheduleData),
    );
  }

  // Save the logged-in doctor's weekly schedule.
  static Future<DoctorScheduleModel> saveSchedule(
    DoctorScheduleModel schedule,
  ) async {
    final response = await ApiClient.dio.put(
      '/doctor/schedule',
      data: schedule.toRequestJson(),
    );

    final responseData = Map<String, dynamic>.from(response.data);

    if (responseData['success'] != true) {
      throw Exception('Unable to save doctor schedule.');
    }

    return DoctorScheduleModel.fromJson(
      Map<String, dynamic>.from(responseData['data']),
    );
  }

  // Generate available appointment slots.
  static Future<Map<String, dynamic>> generateAvailability() async {
    final response = await ApiClient.dio.post('/doctors/availability/generate');

    final responseData = Map<String, dynamic>.from(response.data);

    if (responseData['success'] != true) {
      throw Exception('Unable to generate availability.');
    }

    return Map<String, dynamic>.from(responseData['data']);
  }
}
