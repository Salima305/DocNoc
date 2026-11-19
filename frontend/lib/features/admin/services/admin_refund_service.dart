import '../../../core/network/api_client.dart';
import '../models/refund_model.dart';

class AdminRefundService {
  static Future<List<RefundModel>> getRefunds() async {
    final response = await ApiClient.dio.get('/admin/refunds');

    final data = response.data;

    if (data['success'] != true) {
      throw Exception('Unable to load refunds');
    }

    final List<dynamic> refunds = data['data'] ?? [];

    return refunds
        .map((item) => RefundModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  static Future<void> processRefund(String refundId) async {
    final response = await ApiClient.dio.post(
      '/admin/refunds/$refundId/process',
    );

    if (response.data['success'] != true) {
      throw Exception('Unable to process refund');
    }
  }
}
