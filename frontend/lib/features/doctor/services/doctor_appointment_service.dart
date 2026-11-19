import '../../../core/network/api_client.dart';
import '../models/doctor_appointment_model.dart';

class DoctorAppointmentService {
  // Fetch appointments belonging to the logged-in doctor.
  static Future<List<DoctorAppointmentModel>> getMyAppointments() async {
    final response = await ApiClient.dio.get('/appointments/my');

    final responseData = Map<String, dynamic>.from(response.data);

    if (responseData['success'] != true) {
      throw Exception(responseData['message'] ?? 'Failed to load appointments');
    }

    final appointmentsJson = responseData['data'] as List<dynamic>;

    return appointmentsJson.map((appointment) {
      return DoctorAppointmentModel.fromJson(
        Map<String, dynamic>.from(appointment as Map),
      );
    }).toList();
  }

  // Update an appointment to Completed or No-show.
  static Future<void> updateAppointmentStatus({
    required String appointmentId,
    required String status,
  }) async {
    if (status != 'Completed' && status != 'No-show') {
      throw ArgumentError('Invalid appointment status');
    }

    final response = await ApiClient.dio.patch(
      '/appointments/$appointmentId/status',
      data: {'status': status},
    );

    final responseData = Map<String, dynamic>.from(response.data);

    if (responseData['success'] != true) {
      throw Exception(
        responseData['message'] ?? 'Failed to update appointment',
      );
    }
  }

  // Cancel an appointment by the doctor.
  static Future<void> cancelAppointment({required String appointmentId}) async {
    final response = await ApiClient.dio.patch(
      '/appointments/$appointmentId/cancel-by-doctor',
    );

    final responseData = Map<String, dynamic>.from(response.data);

    if (responseData['success'] != true) {
      throw Exception(
        responseData['message'] ?? 'Failed to cancel appointment',
      );
    }
  }
}
