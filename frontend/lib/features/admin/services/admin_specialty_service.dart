import '../../../core/network/api_client.dart';
import '../models/specialty_model.dart';

class AdminSpecialtyService {
  // Fetch all specialties, including inactive ones.
  static Future<List<SpecialtyModel>> getAllSpecialties() async {
    final response = await ApiClient.dio.get('/admin/specialties');

    final responseData = Map<String, dynamic>.from(response.data);

    if (responseData['success'] != true) {
      throw Exception(responseData['message'] ?? 'Failed to load specialties');
    }

    final specialtiesJson = responseData['data'] as List<dynamic>;

    return specialtiesJson.map((specialty) {
      return SpecialtyModel.fromJson(
        Map<String, dynamic>.from(specialty as Map),
      );
    }).toList();
  }

  // Create a new specialty.
  static Future<void> createSpecialty(String name) async {
    final response = await ApiClient.dio.post(
      '/admin/specialties',
      data: {'name': name.trim()},
    );

    final responseData = Map<String, dynamic>.from(response.data);

    if (responseData['success'] != true) {
      throw Exception(responseData['message'] ?? 'Failed to create specialty');
    }
  }

  // Rename an existing specialty.
  static Future<void> updateSpecialty({
    required String specialtyId,
    required String name,
  }) async {
    final response = await ApiClient.dio.patch(
      '/admin/specialties/$specialtyId',
      data: {'name': name.trim()},
    );

    final responseData = Map<String, dynamic>.from(response.data);

    if (responseData['success'] != true) {
      throw Exception(responseData['message'] ?? 'Failed to update specialty');
    }
  }

  // Activate or deactivate a specialty.
  static Future<void> updateSpecialtyStatus({
    required String specialtyId,
    required bool isActive,
  }) async {
    final response = await ApiClient.dio.patch(
      '/admin/specialties/$specialtyId/status',
      data: {'isActive': isActive},
    );

    final responseData = Map<String, dynamic>.from(response.data);

    if (responseData['success'] != true) {
      throw Exception(
        responseData['message'] ?? 'Failed to update specialty status',
      );
    }
  }
}
