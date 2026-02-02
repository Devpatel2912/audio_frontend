import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:just_audio/just_audio.dart';
import '../services/audio_service.dart';
import '../../../core/models/audio_model.dart';
import '../../../core/constants/api_constants.dart';

part 'audio_player_event.dart';
part 'audio_player_state.dart';

class AudioPlayerBloc extends Bloc<AudioPlayerEvent, AudioPlayerState> {
  final AudioService _audioService = AudioService();
  final AudioPlayer _audioPlayer = AudioPlayer();
  AudioModel? _currentAudio;

  AudioPlayerBloc() : super(AudioPlayerInitial()) {
    _audioPlayer.positionStream.listen((position) {
      if (_currentAudio != null) {
        add(AudioPlayerPositionChanged(position.inSeconds.toDouble()));
      }
    });

    _audioPlayer.playerStateStream.listen((playerState) {
      if (playerState.processingState == ProcessingState.completed) {
        add(AudioPlayerCompleted());
      }
    });

    on<AudioPlayerLoadRequested>(_onAudioPlayerLoadRequested);
    on<AudioPlayerPlayRequested>(_onAudioPlayerPlayRequested);
    on<AudioPlayerPauseRequested>(_onAudioPlayerPauseRequested);
    on<AudioPlayerStopRequested>(_onAudioPlayerStopRequested);
    on<AudioPlayerSeekRequested>(_onAudioPlayerSeekRequested);
    on<AudioPlayerSkipForwardRequested>(_onAudioPlayerSkipForwardRequested);
    on<AudioPlayerSkipBackwardRequested>(_onAudioPlayerSkipBackwardRequested);
    on<AudioPlayerPositionChanged>(_onAudioPlayerPositionChanged);
    on<AudioPlayerCompleted>(_onAudioPlayerCompleted);
    on<AudioPlayerSavePositionRequested>(_onAudioPlayerSavePositionRequested);
    on<AudioPlayerNextRequested>(_onAudioPlayerNextRequested);
    on<AudioPlayerPreviousRequested>(_onAudioPlayerPreviousRequested);
  }

  Future<void> _onAudioPlayerLoadRequested(
    AudioPlayerLoadRequested event,
    Emitter<AudioPlayerState> emit,
  ) async {
    emit(AudioPlayerLoading());
    try {
      _currentAudio = event.audio;
      
      String audioUrl = event.audio.audioFile;
      
      if (audioUrl.isEmpty) {
        emit(const AudioPlayerError("Audio URL is missing"));
        return;
      }
      
      print('🎵 [AUDIO] Original URL: $audioUrl');
      
      // Handle relative URLs (e.g. /media/...)
      if (audioUrl.startsWith('/')) {
         final baseUrl = 'http://${ApiConstants.ipAddress}';
         audioUrl = '$baseUrl$audioUrl';
      } else if (!kIsWeb && Platform.isAndroid) {
        if (audioUrl.contains('127.0.0.1')) {
          audioUrl = audioUrl.replaceAll('127.0.0.1', ApiConstants.ipAddress);
        } else if (audioUrl.contains('localhost')) {
          audioUrl = audioUrl.replaceAll('localhost', ApiConstants.ipAddress);
        }
      }
      
      print('🎵 [AUDIO] Resolved URL: $audioUrl');

      // If we are already playing this audio, just update state (maybe?)
      // But usually LoadRequested means fresh start.
      // Force stop previous
      if (_audioPlayer.playing) {
        await _audioPlayer.stop();
      }

      // Download audio file to temp using authenticated Dio client
      // This bypasses Nginx proxy issues (403) and just_audio header complexity
      print('📥 [AUDIO] Downloading audio data...');
      final file = await _audioService.downloadAudio(event.audio.id);
      print('📂 [AUDIO] File downloaded to: ${file.path}');

      // Play local file
      await _audioPlayer.setFilePath(file.path);
      
      final duration = _audioPlayer.duration;

      // Emit Loaded first so UI updates immediately
      emit(AudioPlayerLoaded(
        audio: event.audio,
        position: event.audio.lastPlayedPosition,
        duration: duration?.inSeconds.toDouble() ?? event.audio.duration,
        isPlaying: true, // Auto play on load
        playlist: event.playlist,
        currentIndex: event.index,
      ));
      
      if (event.audio.lastPlayedPosition > 0) {
        await _audioPlayer.seek(
          Duration(seconds: event.audio.lastPlayedPosition.toInt()),
        );
      }
      
      await _audioPlayer.play();
    } catch (e) {
      emit(AudioPlayerError(e.toString()));
    }
  }

  Future<void> _onAudioPlayerNextRequested(
    AudioPlayerNextRequested event,
    Emitter<AudioPlayerState> emit,
  ) async {
    if (state is AudioPlayerLoaded) {
      final currentState = state as AudioPlayerLoaded;
      if (currentState.playlist.isNotEmpty && currentState.currentIndex < currentState.playlist.length - 1) {
        final nextIndex = currentState.currentIndex + 1;
        final nextAudio = currentState.playlist[nextIndex];
        add(AudioPlayerLoadRequested(nextAudio, playlist: currentState.playlist, index: nextIndex));
      }
    }
  }

  Future<void> _onAudioPlayerPreviousRequested(
    AudioPlayerPreviousRequested event,
    Emitter<AudioPlayerState> emit,
  ) async {
    if (state is AudioPlayerLoaded) {
      final currentState = state as AudioPlayerLoaded;
      if (currentState.playlist.isNotEmpty && currentState.currentIndex > 0) {
        final prevIndex = currentState.currentIndex - 1;
        final prevAudio = currentState.playlist[prevIndex];
        add(AudioPlayerLoadRequested(prevAudio, playlist: currentState.playlist, index: prevIndex));
      } else {
        // Just seek to start
        add(const AudioPlayerSeekRequested(position: 0));
      }
    }
  }

  // ... (Play/Pause/Seek handlers remain same, just ensure they cast to AudioPlayerLoaded)

  Future<void> _onAudioPlayerPlayRequested(
    AudioPlayerPlayRequested event,
    Emitter<AudioPlayerState> emit,
  ) async {
    try {
      await _audioPlayer.play();
      if (state is AudioPlayerLoaded) {
        final currentState = state as AudioPlayerLoaded;
        emit(currentState.copyWith(isPlaying: true));
      }
    } catch (e) {
      emit(AudioPlayerError(e.toString()));
    }
  }

  Future<void> _onAudioPlayerPauseRequested(
    AudioPlayerPauseRequested event,
    Emitter<AudioPlayerState> emit,
  ) async {
    try {
      await _audioPlayer.pause();
      if (state is AudioPlayerLoaded) {
        final currentState = state as AudioPlayerLoaded;
        emit(currentState.copyWith(isPlaying: false));
        add(AudioPlayerSavePositionRequested());
      }
    } catch (e) {
      emit(AudioPlayerError(e.toString()));
    }
  }

  Future<void> _onAudioPlayerStopRequested(
    AudioPlayerStopRequested event,
    Emitter<AudioPlayerState> emit,
  ) async {
    try {
      // 1. Capture data needed for saving
      final currentAudio = _currentAudio;
      final position = state is AudioPlayerLoaded ? (state as AudioPlayerLoaded).position : 0.0;

      // 2. Stop player and Emit Initial immediately to update UI (remove Dismissible)
      await _audioPlayer.stop();
      emit(AudioPlayerInitial());
      _currentAudio = null; // Clear reference for future

      // 3. Perform async save in background (fire and forget for this event handler's perspective regarding UI)
      if (currentAudio != null) {
        _audioService.updateAudioPosition(
          id: currentAudio.id,
          position: position,
        ).ignore(); // .ignore() handles unawaited future, or just don't await. 
        // Note: .ignore() is available in newer Dart versions. If not, just call it.
        // Or better, just await it at the end if we don't mind the event handler taking time, 
        // BUT we already emitted Initial, so UI is happy.
        // However, standard Bloc practice: the handler shouldn't complete until work is done if we want to ensure consistency for tests.
        // But for UI responsiveness, emitting early is key.
        // Let's just await it here. Since we already emitted, the UI rebuilds.
        await _audioService.updateAudioPosition(
          id: currentAudio.id,
          position: position,
        );
      }
    } catch (e) {
      // If error occurs during save/stop, we still want UI to be closed usually?
      // Or emit error?
      // For stop, likely we just force close.
      emit(AudioPlayerInitial()); 
    }
  }

  Future<void> _onAudioPlayerSeekRequested(
    AudioPlayerSeekRequested event,
    Emitter<AudioPlayerState> emit,
  ) async {
    try {
      await _audioPlayer.seek(Duration(seconds: event.position.toInt()));
      if (state is AudioPlayerLoaded) {
        final currentState = state as AudioPlayerLoaded;
        emit(currentState.copyWith(position: event.position));
      }
    } catch (e) {
      emit(AudioPlayerError(e.toString()));
    }
  }

  Future<void> _onAudioPlayerSkipForwardRequested(
    AudioPlayerSkipForwardRequested event,
    Emitter<AudioPlayerState> emit,
  ) async {
    if (state is AudioPlayerLoaded) {
      final currentState = state as AudioPlayerLoaded;
      final newPosition = (currentState.position + 10)
          .clamp(0.0, currentState.duration);
      add(AudioPlayerSeekRequested(position: newPosition));
    }
  }

  Future<void> _onAudioPlayerSkipBackwardRequested(
    AudioPlayerSkipBackwardRequested event,
    Emitter<AudioPlayerState> emit,
  ) async {
    if (state is AudioPlayerLoaded) {
      final currentState = state as AudioPlayerLoaded;
      final newPosition = (currentState.position - 10).clamp(0.0, currentState.duration);
      add(AudioPlayerSeekRequested(position: newPosition));
    }
  }

  void _onAudioPlayerPositionChanged(
    AudioPlayerPositionChanged event,
    Emitter<AudioPlayerState> emit,
  ) {
    if (state is AudioPlayerLoaded) {
      final currentState = state as AudioPlayerLoaded;
      emit(currentState.copyWith(position: event.position));
    }
  }

  void _onAudioPlayerCompleted(
    AudioPlayerCompleted event,
    Emitter<AudioPlayerState> emit,
  ) {
    if (state is AudioPlayerLoaded) {
      final currentState = state as AudioPlayerLoaded;
      emit(currentState.copyWith(isPlaying: false));
      add(AudioPlayerSavePositionRequested());
      
      // Auto play next
      if (currentState.playlist.isNotEmpty && currentState.currentIndex < currentState.playlist.length - 1) {
        add(AudioPlayerNextRequested());
      }
    }
  }

  Future<void> _onAudioPlayerSavePositionRequested(
    AudioPlayerSavePositionRequested event,
    Emitter<AudioPlayerState> emit,
  ) async {
    if (_currentAudio == null) return;

    try {
      final currentState = state as AudioPlayerLoaded;
      final updatedAudio = await _audioService.updateAudioPosition(
        id: _currentAudio!.id,
        position: currentState.position,
      );
      _currentAudio = updatedAudio;
      if (state is AudioPlayerLoaded) {
        final loadedState = state as AudioPlayerLoaded;
        emit(loadedState.copyWith(audio: updatedAudio));
      }
    } catch (e) {
    }
  }

  @override
  Future<void> close() async {
    if (_currentAudio != null && state is AudioPlayerLoaded) {
      final currentState = state as AudioPlayerLoaded;
      await _audioService.updateAudioPosition(
        id: _currentAudio!.id,
        position: currentState.position,
      );
    }
    await _audioPlayer.dispose();
    return super.close();
  }
}
