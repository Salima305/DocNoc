import '../../../core/network/api_client.dart';

class DoctorProfileService {
  // Retrieve the logged-in doctor's existing profile.
  static Future<Map<String, dynamic>> getMyProfile() async {
    final response = await ApiClient.dio.get('/doctors/profile');

    final responseData = Map<String, dynamic>.from(response.data);

    if (responseData['success'] != true) {
      throw Exception('Unable to retrieve doctor profile.');
    }

    return Map<String, dynamic>.from(responseData['data']);
  }

  // Update the doctor's profile and resubmit it for verification.
  static Future<Map<String, dynamic>> updateProfile({
    required String specialtyId,
    required String qualification,
    required String medicalLicenseNumber,
    required int experienceYears,
    required String clinicName,
    required String clinicAddress,
    required double consultationFee,
    required String bio,
  }) async {
    final response = await ApiClient.dio.patch(
      '/doctors/profile',
      data: {
        'specialtyId': specialtyId,
        'qualification': qualification,
        'medicalLicenseNumber': medicalLicenseNumber,
        'experienceYears': experienceYears,
        'clinicName': clinicName,
        'clinicAddress': clinicAddress,
        'consultationFee': consultationFee,
        'bio': bio,
      },
    );

    final responseData = Map<String, dynamic>.from(response.data);

    if (responseData['success'] != true) {
      throw Exception('Unable to update doctor profile.');
    }

    return Map<String, dynamic>.from(responseData['data']);
  }

  static Future<Map<String, dynamic>> updateApprovedProfile({
    required String clinicName,
    required String clinicAddress,
    required double consultationFee,
    required String bio,
  }) async {
    final response = await ApiClient.dio.patch(
      '/doctors/profile/approved',
      data: {
        'clinicName': clinicName,
        'clinicAddress': clinicAddress,
        'consultationFee': consultationFee,
        'bio': bio,
      },
    );

    final responseData = Map<String, dynamic>.from(response.data);

    if (responseData['success'] != true) {
      throw Exception('Unable to update approved doctor profile.');
    }

    return Map<String, dynamic>.from(responseData['data']);
  }
}
