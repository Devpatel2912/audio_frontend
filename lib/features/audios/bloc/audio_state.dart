part of 'audio_bloc.dart';

abstract class AudioState extends Equatable {
  const AudioState();

  @override
  List<Object?> get props => [];
}

class AudioInitial extends AudioState {}

class AudioLoading extends AudioState {}

class AudioLoaded extends AudioState {
  final List<AudioModel> audios;
  final bool hasMore;
  final int currentPage;
  final bool isLoadingMore;

  const AudioLoaded({
    required this.audios,
    required this.hasMore,
    required this.currentPage,
    this.isLoadingMore = false,
  });

  AudioLoaded copyWith({
    List<AudioModel>? audios,
    bool? hasMore,
    int? currentPage,
    bool? isLoadingMore,
  }) {
    return AudioLoaded(
      audios: audios ?? this.audios,
      hasMore: hasMore ?? this.hasMore,
      currentPage: currentPage ?? this.currentPage,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }

  @override
  List<Object?> get props => [audios, hasMore, currentPage, isLoadingMore];
}

class AudioUploading extends AudioState {
  final double progress;

  const AudioUploading({this.progress = 0.0});

  @override
  List<Object?> get props => [progress];
}

class AudioError extends AudioState {
  final String message;

  const AudioError(this.message);

  @override
  List<Object?> get props => [message];
}

