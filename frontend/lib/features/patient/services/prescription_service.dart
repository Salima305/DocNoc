import '../../../core/network/api_client.dart';
import '../models/prescription_model.dart';

class PrescriptionService {
  static Future<List<PrescriptionModel>> getMyPrescriptions() async {
    final response = await ApiClient.dio.get('/prescriptions/my');

    final responseData = Map<String, dynamic>.from(response.data);

    if (responseData['success'] != true) {
      throw Exception(
        responseData['message'] ?? 'Unable to load prescriptions',
      );
    }

    final prescriptionsJson = responseData['data'] as List<dynamic>;

    return prescriptionsJson.map((prescription) {
      return PrescriptionModel.fromJson(
        Map<String, dynamic>.from(prescription as Map),
      );
    }).toList();
  }

  static Future<PrescriptionModel> getPrescriptionById(
    String prescriptionId,
  ) async {
    final response = await ApiClient.dio.get('/prescriptions/$prescriptionId');

    final responseData = Map<String, dynamic>.from(response.data);

    if (responseData['success'] != true) {
      throw Exception(responseData['message'] ?? 'Unable to load prescription');
    }

    return PrescriptionModel.fromJson(
      Map<String, dynamic>.from(responseData['data']),
    );
  }
}
