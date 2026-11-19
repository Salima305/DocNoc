import '../../../core/network/api_client.dart';

class DoctorReviewService {
  static Future<List<Map<String, dynamic>>> getMyReviews() async {
    final response = await ApiClient.dio.get('/reviews/doctor/my');

    final responseData = Map<String, dynamic>.from(response.data);

    if (responseData['success'] != true) {
      throw Exception(responseData['message'] ?? 'Failed to load reviews');
    }

    final reviews = responseData['data'] as List? ?? [];

    return reviews
        .map((review) => Map<String, dynamic>.from(review as Map))
        .toList();
  }
}
