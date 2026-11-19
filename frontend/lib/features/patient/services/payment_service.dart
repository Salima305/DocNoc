import '../../../core/network/api_client.dart';
import '../models/payment_order_model.dart';

class PaymentService {
  static Future<PaymentOrderModel> createOrder({
    required String reservationId,
  }) async {
    final response = await ApiClient.dio.post('/payments/$reservationId/order');

    final responseData = Map<String, dynamic>.from(response.data);

    if (responseData['success'] != true) {
      throw Exception(
        responseData['message'] ?? 'Unable to create payment order',
      );
    }

    final data = Map<String, dynamic>.from(responseData['data']);

    return PaymentOrderModel.fromJson(data);
  }

  static Future<Map<String, dynamic>> verifyPayment({
    required String reservationId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    final response = await ApiClient.dio.post(
      '/payments/verify',
      data: {
        'reservationId': reservationId,
        'razorpayOrderId': razorpayOrderId,
        'razorpayPaymentId': razorpayPaymentId,
        'razorpaySignature': razorpaySignature,
      },
    );

    final responseData = Map<String, dynamic>.from(response.data);

    if (responseData['success'] != true) {
      throw Exception(responseData['message'] ?? 'Payment verification failed');
    }

    return Map<String, dynamic>.from(responseData['data']);
  }
}
