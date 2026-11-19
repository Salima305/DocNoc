import '../../../core/network/api_client.dart';
import '../models/review_model.dart';

class ReviewService {
  // Submit a review for a completed appointment.
  static Future<ReviewModel> createReview({
    required String appointmentId,
    required int rating,
    String comment = '',
  }) async {
    final response = await ApiClient.dio.post(
      '/reviews/$appointmentId',
      data: {'rating': rating, 'comment': comment.trim()},
    );

    final responseData = Map<String, dynamic>.from(response.data);

    if (responseData['success'] != true) {
      throw Exception(responseData['message'] ?? 'Unable to submit review');
    }

    return ReviewModel.fromJson(
      Map<String, dynamic>.from(responseData['data'] as Map),
    );
  }

  // Retrieve reviews submitted by the logged-in patient.
  static Future<List<ReviewModel>> getMyReviews() async {
    final response = await ApiClient.dio.get('/reviews/my');

    final responseData = Map<String, dynamic>.from(response.data);

    if (responseData['success'] != true) {
      throw Exception(responseData['message'] ?? 'Unable to load reviews');
    }

    final reviewsJson = responseData['data'] as List<dynamic>;

    return reviewsJson.map((review) {
      return ReviewModel.fromJson(Map<String, dynamic>.from(review as Map));
    }).toList();
  }
}
