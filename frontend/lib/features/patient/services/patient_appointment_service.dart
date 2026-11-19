import '../../../core/network/api_client.dart';
import '../models/patient_appointment_model.dart';

class PatientAppointmentService {
  // Fetch appointments belonging to the logged-in patient.
  static Future<List<PatientAppointmentModel>> getMyAppointments() async {
    final response = await ApiClient.dio.get('/appointments/my');

    final responseData = Map<String, dynamic>.from(response.data);

    if (responseData['success'] != true) {
      throw Exception(responseData['message'] ?? 'Failed to load appointments');
    }

    final appointmentsJson = responseData['data'] as List<dynamic>;

    return appointmentsJson.map((appointment) {
      return PatientAppointmentModel.fromJson(
        Map<String, dynamic>.from(appointment as Map),
      );
    }).toList();
  }

  // Cancel an appointment belonging to the logged-in patient.
  static Future<void> cancelAppointment({required String appointmentId}) async {
    final response = await ApiClient.dio.patch(
      '/appointments/$appointmentId/cancel',
    );

    final responseData = Map<String, dynamic>.from(response.data);

    if (responseData['success'] != true) {
      throw Exception(
        responseData['message'] ?? 'Failed to cancel appointment',
      );
    }
  }
}
