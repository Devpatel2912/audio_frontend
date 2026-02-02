part of 'audio_bloc.dart';

abstract class AudioEvent extends Equatable {
  const AudioEvent();

  @override
  List<Object?> get props => [];
}

class AudioLoadRequested extends AudioEvent {
  final int? folderId;

  const AudioLoadRequested({this.folderId});

  @override
  List<Object?> get props => [folderId];
}

class AudioLoadMoreRequested extends AudioEvent {
  final int? folderId;

  const AudioLoadMoreRequested({this.folderId});

  @override
  List<Object?> get props => [folderId];
}

class AudioUploadRequested extends AudioEvent {
  final String title;
  final PlatformFile file;
  final double duration;
  final int? folderId;

  const AudioUploadRequested({
    required this.title,
    required this.file,
    required this.duration,
    this.folderId,
  });

  @override
  List<Object?> get props => [title, file, duration, folderId];
}

class AudioUploadMultipleRequested extends AudioEvent {
  final List<PlatformFile> files;
  final int? folderId;
  final String? folderName;

  const AudioUploadMultipleRequested({
    required this.files,
    this.folderId,
    this.folderName,
  });

  @override
  List<Object?> get props => [files, folderId, folderName];
}

class AudioDeleteRequested extends AudioEvent {
  final int id;

  const AudioDeleteRequested(this.id);

  @override
  List<Object?> get props => [id];
}

class AudioUploadProgressUpdated extends AudioEvent {
  final double progress;

  const AudioUploadProgressUpdated(this.progress);

  @override
  List<Object?> get props => [progress];
}

