import '../../../core/network/api_client.dart';
import '../models/booking_reservation_model.dart';

class BookingService {
  static Future<BookingReservationModel> reserveSlot({
    required String availabilityId,
  }) async {
    final response = await ApiClient.dio.post(
      '/appointments/book',
      data: {'availabilityId': availabilityId},
    );

    final responseData = Map<String, dynamic>.from(response.data);

    if (responseData['success'] != true) {
      throw Exception(
        responseData['message'] ?? 'Unable to reserve appointment slot',
      );
    }

    final data = Map<String, dynamic>.from(responseData['data']);

    return BookingReservationModel.fromJson(data);
  }
}
