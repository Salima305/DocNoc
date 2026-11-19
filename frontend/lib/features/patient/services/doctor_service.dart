import '../../../core/network/api_client.dart';
import '../models/doctor_model.dart';

class DoctorService {
  static Future<List<DoctorModel>> getApprovedDoctors() async {
    final response = await ApiClient.dio.get('/doctors/');

    final responseData = Map<String, dynamic>.from(response.data);

    if (responseData['success'] != true) {
      throw Exception(responseData['message'] ?? 'Unable to load doctors');
    }

    final doctorsJson = responseData['data'] as List<dynamic>;

    return doctorsJson.map((doctor) {
      return DoctorModel.fromJson(Map<String, dynamic>.from(doctor as Map));
    }).toList();
  }
}
