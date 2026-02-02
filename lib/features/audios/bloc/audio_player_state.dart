part of 'audio_player_bloc.dart';

abstract class AudioPlayerState extends Equatable {
  const AudioPlayerState();

  @override
  List<Object?> get props => [];
}

class AudioPlayerInitial extends AudioPlayerState {}

class AudioPlayerLoading extends AudioPlayerState {}

class AudioPlayerLoaded extends AudioPlayerState {
  final AudioModel audio;
  final double position;
  final double duration;
  final bool isPlaying;
  final List<AudioModel> playlist;
  final int currentIndex;

  const AudioPlayerLoaded({
    required this.audio,
    required this.position,
    required this.duration,
    required this.isPlaying,
    this.playlist = const [],
    this.currentIndex = 0,
  });

  AudioPlayerLoaded copyWith({
    AudioModel? audio,
    double? position,
    double? duration,
    bool? isPlaying,
    List<AudioModel>? playlist,
    int? currentIndex,
  }) {
    return AudioPlayerLoaded(
      audio: audio ?? this.audio,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      isPlaying: isPlaying ?? this.isPlaying,
      playlist: playlist ?? this.playlist,
      currentIndex: currentIndex ?? this.currentIndex,
    );
  }

  @override
  List<Object?> get props => [audio, position, duration, isPlaying, playlist, currentIndex];
}

class AudioPlayerError extends AudioPlayerState {
  final String message;

  const AudioPlayerError(this.message);

  @override
  List<Object?> get props => [message];
}

