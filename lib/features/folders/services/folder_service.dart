import 'package:hive/hive.dart';
import '../../../core/api/api_client.dart';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import '../../../core/models/folder_model.dart';

import '../../../core/models/paginated_response.dart';

class FolderService {
  final ApiClient _apiClient = ApiClient();

  Future<List<FolderModel>> getFolders({String type = 'audio'}) async {
    final hiveBox = Hive.box('folders');
    final cacheKey = 'folder_list_$type';

    try {
      final response = await _apiClient.dio.get(
        '/folders/list/',
        queryParameters: {'type': type},
      );
      
      // Cache response (response.data is usually Map or List)
      await hiveBox.put(cacheKey, response.data);

      if (response.data is Map<String, dynamic>) {
          final paginatedResponse = PaginatedResponse<FolderModel>.fromJson(
            response.data as Map<String, dynamic>,
            FolderModel.fromJson,
          );
          return paginatedResponse.results;
      }
      
      if (response.data is List) {
        return (response.data as List<dynamic>)
            .map((json) => FolderModel.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      
      return [];
    } catch (e) {
      if (hiveBox.containsKey(cacheKey)) {
        final cachedData = hiveBox.get(cacheKey);
        if (cachedData is Map<dynamic, dynamic>) {
             final paginatedResponse = PaginatedResponse<FolderModel>.fromJson(
              Map<String, dynamic>.from(cachedData),
              FolderModel.fromJson,
            );
            return paginatedResponse.results;
        }
        if (cachedData is List) {
          return (cachedData)
            .map((json) => FolderModel.fromJson(Map<String, dynamic>.from(json)))
            .toList();
        }
      }
      rethrow;
    }
  }

  Future<FolderModel> getFolder(int id) async {
    final response = await _apiClient.dio.get('/folders/$id/');
    return FolderModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<FolderModel> createFolder({
    required String name,
    String type = 'audio',
  }) async {
    final response = await _apiClient.dio.post(
      '/folders/create/',
      data: {
        'name': name,
        'folder_type': type,
      },
    );
    return FolderModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<FolderModel> updateFolder({
    required int id,
    required String name,
  }) async {
    final response = await _apiClient.dio.patch(
      '/folders/$id/',
      data: {
        'name': name,
      },
    );
    return FolderModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> deleteFolder(int id) async {
    await _apiClient.dio.delete('/folders/$id/');
  }

  Future<FolderModel> uploadFolderWithAudios({
    required String name,
    required List<PlatformFile> files,
    required Function(int, int) onSendProgress,
  }) async {
    final formData = FormData();
    formData.fields.add(MapEntry('folder_name', name));

    for (var file in files) {
      if (file.path != null) {
        formData.files.add(MapEntry(
          'audio_files',
          await MultipartFile.fromFile(file.path!, filename: file.name),
        ));
      } else if (file.bytes != null) {
        formData.files.add(MapEntry(
          'audio_files',
          MultipartFile.fromBytes(file.bytes!, filename: file.name),
        ));
      }
    }

    final response = await _apiClient.dio.post(
      '/audios/upload-multiple/',
      data: formData,
      onSendProgress: onSendProgress,
    );
    return FolderModel.fromJson(response.data['folder'] as Map<String, dynamic>);
  }

}
