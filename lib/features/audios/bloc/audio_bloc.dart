import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import '../services/audio_service.dart';
import '../../../core/models/audio_model.dart';

part 'audio_event.dart';
part 'audio_state.dart';

class AudioBloc extends Bloc<AudioEvent, AudioState> {
  final AudioService _audioService = AudioService();

  AudioBloc() : super(AudioInitial()) {
    on<AudioLoadRequested>(_onAudioLoadRequested);
    on<AudioLoadMoreRequested>(_onAudioLoadMoreRequested);
    on<AudioUploadRequested>(_onAudioUploadRequested);
    on<AudioUploadMultipleRequested>(_onAudioUploadMultipleRequested);
    on<AudioDeleteRequested>(_onAudioDeleteRequested);
    on<AudioUploadProgressUpdated>(_onAudioUploadProgressUpdated);
  }

  void _onAudioUploadProgressUpdated(
    AudioUploadProgressUpdated event,
    Emitter<AudioState> emit,
  ) {
    emit(AudioUploading(progress: event.progress));
  }

  Future<void> _onAudioLoadRequested(
    AudioLoadRequested event,
    Emitter<AudioState> emit,
  ) async {
    emit(AudioLoading());
    try {
      final response = await _audioService.getAudios(
        folderId: event.folderId,
        page: 1,
      );
      emit(AudioLoaded(
        audios: response.results,
        hasMore: response.next != null,
        currentPage: 1,
      ));
    } catch (e) {
      emit(AudioError(e.toString()));
    }
  }

  Future<void> _onAudioLoadMoreRequested(
    AudioLoadMoreRequested event,
    Emitter<AudioState> emit,
  ) async {
    if (state is AudioLoaded) {
      final currentState = state as AudioLoaded;
      if (!currentState.hasMore || currentState.isLoadingMore) return;

      emit(currentState.copyWith(isLoadingMore: true));

      try {
        final response = await _audioService.getAudios(
          folderId: event.folderId,
          page: currentState.currentPage + 1,
        );
        emit(AudioLoaded(
          audios: [...currentState.audios, ...response.results],
          hasMore: response.next != null,
          currentPage: currentState.currentPage + 1,
        ));
      } catch (e) {
        emit(currentState.copyWith(isLoadingMore: false));
        emit(AudioError(e.toString()));
      }
    }
  }

  Future<void> _onAudioUploadRequested(
    AudioUploadRequested event,
    Emitter<AudioState> emit,
  ) async {
    final previousState = state; // Capture previous state
    emit(const AudioUploading(progress: 0.0));
    try {
      final audio = await _audioService.uploadAudio(
        title: event.title,
        file: event.file,
        duration: event.duration,
        folderId: event.folderId,
        onSendProgress: (sent, total) {
           // We can't emit here easily without losing 'previousState' context if we didn't store it 
           // but we are just emitting progress.
           // To be perfectly safe we could assume uploading state.
        },
      );
      
      // Since onSendProgress is a callback, we can't easily emit from it using the main emitter if we await uploadAudio.
      // But we handled progress via internal event... wait.
      // The onSendProgress adds an event: AudioUploadProgressUpdated.
      // That event handler emits AudioUploading(progress).
      // So 'state' WILL change during await.
      
      // So 'previousState' is valuable.
      
      if (previousState is AudioLoaded) {
        final currentState = previousState; // Use captured state
        emit(AudioLoaded(
          audios: [audio, ...currentState.audios],
          hasMore: currentState.hasMore,
          currentPage: currentState.currentPage,
        ));
      } else {
        add(AudioLoadRequested(folderId: event.folderId));
      }
    } catch (e) {
      emit(AudioError(e.toString()));
    }
  }

  Future<void> _onAudioUploadMultipleRequested(
    AudioUploadMultipleRequested event,
    Emitter<AudioState> emit,
  ) async {
    emit(const AudioUploading(progress: 0.0));
    try {
      final newAudios = await _audioService.uploadMultipleAudios(
        files: event.files,
        folderId: event.folderId,
        folderName: event.folderName,
        onSendProgress: (sent, total) {
          if (total > 0) {
            add(AudioUploadProgressUpdated(sent / total));
          }
        },
      );

      if (state is AudioLoaded) {
        final currentState = state as AudioLoaded;
        emit(AudioLoaded(
          audios: [...newAudios, ...currentState.audios],
          hasMore: currentState.hasMore,
          currentPage: currentState.currentPage,
        ));
      } 
      add(AudioLoadRequested(folderId: event.folderId));
      
    } catch (e) {
      emit(AudioError(e.toString()));
    }
  }

  Future<void> _onAudioDeleteRequested(
    AudioDeleteRequested event,
    Emitter<AudioState> emit,
  ) async {
    try {
      await _audioService.deleteAudio(event.id);
      if (state is AudioLoaded) {
        final currentState = state as AudioLoaded;
        emit(AudioLoaded(
          audios: currentState.audios
              .where((audio) => audio.id != event.id)
              .toList(),
          hasMore: currentState.hasMore,
          currentPage: currentState.currentPage,
        ));
      }
    } catch (e) {
      emit(AudioError(e.toString()));
    }
  }
}

