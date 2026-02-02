import 'package:dio/dio.dart';
import '../../../core/api/api_client.dart';
import '../../../core/models/audio_model.dart';


class HomeService {
  final ApiClient _apiClient = ApiClient();

  Future<Map<String, List<dynamic>>> getRecentItems() async {
    try {
      final response = await _apiClient.dio.get('/auth/recent/');

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        
        final audios = (data['audios'] as List<dynamic>)
            .map((json) => AudioModel.fromJson(json))
            .toList();
            
        return {
          'audios': audios,
        };
      }
      throw Exception('Failed to load recent items');
    } catch (e) {
      throw Exception('Error fetching recent items: $e');
    }
  }
}
