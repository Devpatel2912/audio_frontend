part of 'audio_player_bloc.dart';

abstract class AudioPlayerEvent extends Equatable {
  const AudioPlayerEvent();

  @override
  List<Object?> get props => [];
}

class AudioPlayerLoadRequested extends AudioPlayerEvent {
  final AudioModel audio;
  final List<AudioModel> playlist;
  final int index;

  const AudioPlayerLoadRequested(this.audio, {this.playlist = const [], this.index = 0});

  @override
  List<Object?> get props => [audio, playlist, index];
}

class AudioPlayerNextRequested extends AudioPlayerEvent {}

class AudioPlayerPreviousRequested extends AudioPlayerEvent {}

class AudioPlayerPlayRequested extends AudioPlayerEvent {}

class AudioPlayerPauseRequested extends AudioPlayerEvent {}

class AudioPlayerStopRequested extends AudioPlayerEvent {}

class AudioPlayerSeekRequested extends AudioPlayerEvent {
  final double position;

  const AudioPlayerSeekRequested({required this.position});

  @override
  List<Object?> get props => [position];
}

class AudioPlayerSkipForwardRequested extends AudioPlayerEvent {}

class AudioPlayerSkipBackwardRequested extends AudioPlayerEvent {}

class AudioPlayerPositionChanged extends AudioPlayerEvent {
  final double position;

  const AudioPlayerPositionChanged(this.position);

  @override
  List<Object?> get props => [position];
}

class AudioPlayerCompleted extends AudioPlayerEvent {}

class AudioPlayerSavePositionRequested extends AudioPlayerEvent {}

