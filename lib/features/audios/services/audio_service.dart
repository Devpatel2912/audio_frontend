import 'dart:io';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import '../../../core/api/api_client.dart';
import '../../../core/models/audio_model.dart';
import '../../../core/models/paginated_response.dart';

class AudioService {
  final ApiClient _apiClient = ApiClient();

  Future<PaginatedResponse<AudioModel>> getAudios({int? folderId, int? page}) async {
    final hiveBox = Hive.box('audios');
    final cacheKey = 'audios_${folderId ?? 'root'}_${page ?? 1}';

    try {
      final queryParams = <String, dynamic>{};
      if (folderId != null) queryParams['folder'] = folderId;
      if (page != null) queryParams['page'] = page;

      final response = await _apiClient.dio.get(
        '/audios/',
        queryParameters: queryParams.isEmpty ? null : queryParams,
      );

      print('📥 [AUDIO] getAudios response type: ${response.data.runtimeType}');
      if (response.data is String) {
        print('❌ [AUDIO] raw response: ${response.data}');
      }

      // Cache the raw data
      await hiveBox.put(cacheKey, response.data);

      if (response.data is List) {
        final list = (response.data as List<dynamic>)
            .map((json) => AudioModel.fromJson(json as Map<String, dynamic>))
            .toList();
        return PaginatedResponse(
          count: list.length,
          results: list,
          next: null,
          previous: null,
        );
      }
      
      if (response.data is! Map<String, dynamic>) {
         print('❌ [AUDIO] Expected Map or List but got: ${response.data.runtimeType}');
         throw Exception("Invalid response format: ${response.data.runtimeType}");
      }

      return PaginatedResponse.fromJson(
        response.data as Map<String, dynamic>,
        (json) => AudioModel.fromJson(json),
      );
    } catch (e) {
      // Fallback to cache if network fails
      if (hiveBox.containsKey(cacheKey)) {
        final cachedData = hiveBox.get(cacheKey);
        
        if (cachedData is List) {
           final list = (cachedData)
            .map((json) => AudioModel.fromJson(Map<String, dynamic>.from(json)))
            .toList();
            return PaginatedResponse(
              count: list.length,
              results: list,
              next: null,
              previous: null,
            );
        } else {
             return PaginatedResponse.fromJson(
              Map<String, dynamic>.from(cachedData),
              (json) => AudioModel.fromJson(json),
            );
        }
      }
      rethrow;
    }
  }

  Future<AudioModel> getAudio(int id) async {
    final response = await _apiClient.dio.get('/audios/$id/');
    return AudioModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<AudioModel> uploadAudio({
    required String title,
    required PlatformFile file,
    required double duration,
    int? folderId,
    void Function(int, int)? onSendProgress,
  }) async {
    MultipartFile multipartFile;

    if (file.bytes != null) {
      // Web or bytes populated
      multipartFile = MultipartFile.fromBytes(
        file.bytes!,
        filename: file.name,
      );
    } else if (file.path != null) {
      // Mobile / Desktop
      multipartFile = await MultipartFile.fromFile(
        file.path!,
        filename: file.name,
      );
    } else {
      throw Exception('Unsupported file source: No bytes or path available');
    }

    final formData = FormData.fromMap({
      'title': title,
      'audio': multipartFile, // Key changed to 'audio'
      'duration': duration,
      if (folderId != null) 'folder': folderId,
    });

    final response = await _apiClient.dio.post(
      '/audios/upload/',
      data: formData,
      onSendProgress: onSendProgress,
    );
    
    print('📤 [AUDIO] uploadAudio response type: ${response.data.runtimeType}');
    print('📦 [AUDIO] uploadAudio Data: ${response.data}'); // Log the data
    if (response.data is String) {
      print('❌ [AUDIO] uploadAudio raw response: ${response.data}');
      throw Exception('Server returned text instead of JSON: ${response.data}');
    }

    return AudioModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<List<AudioModel>> uploadMultipleAudios({
    required List<PlatformFile> files,
    int? folderId,
    String? folderName,
    void Function(int, int)? onSendProgress,
  }) async {
    final formData = FormData();
    if (folderId != null) formData.fields.add(MapEntry('folder', folderId.toString()));
    if (folderName != null) formData.fields.add(MapEntry('folder_name', folderName));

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
    
    print('📤 [AUDIO] uploadMultipleAudios response type: ${response.data.runtimeType}');
    if (response.data is String) {
      print('❌ [AUDIO] uploadMultipleAudios raw response: ${response.data}');
      throw Exception('Server returned text instead of JSON: ${response.data}');
    }

    final list = (response.data['uploaded_audios'] as List<dynamic>)
          .map((json) => AudioModel.fromJson(json as Map<String, dynamic>))
          .toList();
    return list;
  }

  Future<File> downloadAudio(int audioId) async {
    try {
      final response = await _apiClient.dio.get(
        '/audios/$audioId/stream/',
        options: Options(responseType: ResponseType.bytes),
      );

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/audio_$audioId.mp3');
      await file.writeAsBytes(response.data);
      return file;
    } catch (e) {
      print('❌ [AUDIO] Download error: $e');
      rethrow;
    }
  }

  Future<AudioModel> updateAudioPosition({
    required int id,
    required double position,
  }) async {
    final response = await _apiClient.dio.patch(
      '/audios/$id/position/',
      data: {'last_played_position': position},
    );
    return AudioModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> deleteAudio(int id) async {
    await _apiClient.dio.delete('/audios/$id/');
  }
}

