import '../../../core/network/api_client.dart';
import '../models/pending_doctor_model.dart';

class AdminDoctorService {
  // Fetch all doctors waiting for Admin approval.
  static Future<List<PendingDoctorModel>> getPendingDoctors() async {
    final response = await ApiClient.dio.get('/admin/doctors/pending');

    final responseData = Map<String, dynamic>.from(response.data);

    if (responseData['success'] != true) {
      throw Exception(
        responseData['message'] ?? 'Failed to load pending doctors',
      );
    }

    final doctorsJson = responseData['data'] as List<dynamic>;

    return doctorsJson.map((doctor) {
      return PendingDoctorModel.fromJson(
        Map<String, dynamic>.from(doctor as Map),
      );
    }).toList();
  }

  // Approve a pending doctor.
  static Future<void> approveDoctor(String doctorId) async {
    final response = await ApiClient.dio.patch(
      '/admin/doctors/$doctorId/approve',
    );

    final responseData = Map<String, dynamic>.from(response.data);

    if (responseData['success'] != true) {
      throw Exception(responseData['message'] ?? 'Failed to approve doctor');
    }
  }

  // Reject a pending doctor with a reason.
  static Future<void> rejectDoctor({
    required String doctorId,
    required String reason,
  }) async {
    final response = await ApiClient.dio.patch(
      '/admin/doctors/$doctorId/reject',
      data: {'reason': reason},
    );

    final responseData = Map<String, dynamic>.from(response.data);

    if (responseData['success'] != true) {
      throw Exception(responseData['message'] ?? 'Failed to reject doctor');
    }
  }
}
