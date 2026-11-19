import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';

class PatientProfileService {
  // Retrieve the logged-in patient's profile.
  static Future<Map<String, dynamic>> getMyProfile() async {
    try {
      final response = await ApiClient.dio.get('/patients/profile');

      return Map<String, dynamic>.from(response.data);
    } on DioException {
      rethrow;
    }
  }

  // Update the patient's name and phone number.
  static Future<Map<String, dynamic>> updateMyProfile({
    required String name,
    String? phoneNumber,
  }) async {
    try {
      final response = await ApiClient.dio.patch(
        '/patients/profile',
        data: {'name': name.trim(), 'phoneNumber': phoneNumber?.trim() ?? ''},
      );

      return Map<String, dynamic>.from(response.data);
    } on DioException {
      rethrow;
    }
  }
}
