part of 'folder_bloc.dart';

abstract class FolderEvent extends Equatable {
  const FolderEvent();

  @override
  List<Object?> get props => [];
}

class FolderLoadRequested extends FolderEvent {
  const FolderLoadRequested();
  @override
  List<Object?> get props => [];
}

class FolderCreateRequested extends FolderEvent {
  final String name;
  const FolderCreateRequested(this.name);

  @override
  List<Object?> get props => [name];
}

class FolderCreateWithAudiosRequested extends FolderEvent {
  final String name;
  final List<PlatformFile> files;

  const FolderCreateWithAudiosRequested(this.name, this.files);

  @override
  List<Object?> get props => [name, files];
}



class FolderDeleteRequested extends FolderEvent {
  final int id;
  const FolderDeleteRequested(this.id);

  @override
  List<Object?> get props => [id];
}
