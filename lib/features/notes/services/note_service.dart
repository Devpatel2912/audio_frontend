import '../../../core/api/api_client.dart';
import '../../../core/models/note_model.dart';

import '../../../core/models/paginated_response.dart';

class NoteService {
  final ApiClient _apiClient = ApiClient();

  Future<List<NoteModel>> getNotesByAudio(int audioId) async {
    final response = await _apiClient.dio.get('/notes/audio/$audioId/');
    
    if (response.data is Map<String, dynamic>) {
        final paginatedResponse = PaginatedResponse<NoteModel>.fromJson(
          response.data as Map<String, dynamic>,
          NoteModel.fromJson,
        );
        return paginatedResponse.results;
    }

    if (response.data is List) {
      return (response.data as List<dynamic>)
          .map((json) => NoteModel.fromJson(json as Map<String, dynamic>))
          .toList();
    }
    
    return [];
  }

  Future<List<NoteModel>> getNotesByPdf(int pdfId) async {
    final response = await _apiClient.dio.get('/notes/pdf/$pdfId/');
    
    if (response.data is Map<String, dynamic>) {
        final paginatedResponse = PaginatedResponse<NoteModel>.fromJson(
          response.data as Map<String, dynamic>,
          NoteModel.fromJson,
        );
        return paginatedResponse.results;
    }

    if (response.data is List) {
      return (response.data as List<dynamic>)
          .map((json) => NoteModel.fromJson(json as Map<String, dynamic>))
          .toList();
    }
    
    return [];
  }

  Future<NoteModel> createNote({
    int? audioId,
    int? pdfId,
    required String noteText,
    double? audioTimestamp,
    int? pageNumber,
  }) async {
    final Map<String, dynamic> data = {
      'note_text': noteText,
    };
    if (audioId != null) data['audio'] = audioId;
    if (pdfId != null) data['pdf'] = pdfId;
    if (audioTimestamp != null) data['audio_timestamp'] = audioTimestamp;
    if (pageNumber != null) data['page_number'] = pageNumber;

    final response = await _apiClient.dio.post(
      '/notes/',
      data: data,
    );
    return NoteModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<NoteModel> updateNote({
    required int id,
    required String noteText,
    double? audioTimestamp,
    int? pageNumber,
  }) async {
    final Map<String, dynamic> data = {
      'note_text': noteText,
    };
    if (audioTimestamp != null) data['audio_timestamp'] = audioTimestamp;
    if (pageNumber != null) data['page_number'] = pageNumber;

    final response = await _apiClient.dio.patch(
      '/notes/$id/',
      data: data,
    );
    return NoteModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> deleteNote(int id) async {
    await _apiClient.dio.delete('/notes/$id/');
  }
}

