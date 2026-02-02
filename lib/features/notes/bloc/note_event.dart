part of 'note_bloc.dart';

abstract class NoteEvent extends Equatable {
  const NoteEvent();

  @override
  List<Object?> get props => [];
}

class NoteLoadRequested extends NoteEvent {
  final int? audioId;
  final int? pdfId;

  const NoteLoadRequested({this.audioId, this.pdfId});

  @override
  List<Object?> get props => [audioId, pdfId];
}

class NoteCreateRequested extends NoteEvent {
  final int? audioId;
  final int? pdfId;
  final String noteText;
  final double? audioTimestamp;
  final int? pageNumber;

  const NoteCreateRequested({
    this.audioId,
    this.pdfId,
    required this.noteText,
    this.audioTimestamp,
    this.pageNumber,
  });

  @override
  List<Object?> get props => [audioId, pdfId, noteText, audioTimestamp, pageNumber];
}

class NoteDeleteRequested extends NoteEvent {
  final int id;

  const NoteDeleteRequested(this.id);

  @override
  List<Object?> get props => [id];
}

class NoteUpdateRequested extends NoteEvent {
  final int id;
  final String noteText;
  final double? audioTimestamp;
  final int? pageNumber;

  const NoteUpdateRequested({
    required this.id,
    required this.noteText,
    this.audioTimestamp,
    this.pageNumber,
  });

  @override
  List<Object?> get props => [id, noteText, audioTimestamp, pageNumber];
}

