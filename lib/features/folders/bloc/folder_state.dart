part of 'folder_bloc.dart';

abstract class FolderState extends Equatable {
  const FolderState();

  @override
  List<Object?> get props => [];
}

class FolderInitial extends FolderState {}

class FolderLoading extends FolderState {}

class FolderUploading extends FolderState {
  final double progress;

  const FolderUploading(this.progress);

  @override
  List<Object?> get props => [progress];
}

class FolderLoaded extends FolderState {
  final List<FolderModel> folders;

  const FolderLoaded(this.folders);

  @override
  List<Object?> get props => [folders];
}

class FolderError extends FolderState {
  final String message;

  const FolderError(this.message);

  @override
  List<Object?> get props => [message];
}
