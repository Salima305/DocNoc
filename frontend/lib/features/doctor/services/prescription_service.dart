import '../../../core/network/api_client.dart';

class PrescriptionService {
  static Future<void> createPrescription({
    required String appointmentId,
    required String diagnosis,
    required List<Map<String, dynamic>> medicines,
    String instructions = '',
  }) async {
    final response = await ApiClient.dio.post(
      '/prescriptions/$appointmentId',
      data: {
        'diagnosis': diagnosis,
        'medicines': medicines,
        'instructions': instructions,
      },
    );

    final responseData = Map<String, dynamic>.from(response.data);

    if (responseData['success'] != true) {
      throw Exception(
        responseData['message'] ?? 'Failed to create prescription',
      );
    }
  }

  static Future<Map<String, dynamic>> getPrescriptionByAppointment(
    String appointmentId,
  ) async {
    final response = await ApiClient.dio.get(
      '/prescriptions/appointment/$appointmentId',
    );

    final responseData = Map<String, dynamic>.from(response.data);

    if (responseData['success'] != true) {
      throw Exception(responseData['message'] ?? 'Failed to load prescription');
    }

    return Map<String, dynamic>.from(responseData['data']);
  }
}
