import '../../../core/network/api_client.dart';
import '../models/specialty_model.dart';

class SpecialtyService {
  static Future<List<Specialty>> getActiveSpecialties() async {
    final response = await ApiClient.dio.get('/specialties');

    final List<dynamic> specialtiesJson = response.data['data'];

    return specialtiesJson.map((json) => Specialty.fromJson(json)).toList();
  }
}
