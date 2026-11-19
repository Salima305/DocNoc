import '../../../core/network/api_client.dart';
import '../models/availability_model.dart';

class AvailabilityService {
  static Future<List<AvailabilityModel>> getAvailableSlots({
    required String doctorUserId,
  }) async {
    final response = await ApiClient.dio.get(
      '/doctors/$doctorUserId/availability',
    );

    final responseData = Map<String, dynamic>.from(response.data);

    if (responseData['success'] != true) {
      throw Exception(
        responseData['message'] ?? 'Unable to load available slots',
      );
    }

    final slotsJson = responseData['data'] as List<dynamic>;

    return slotsJson.map((slot) {
      return AvailabilityModel.fromJson(Map<String, dynamic>.from(slot as Map));
    }).toList();
  }
}
