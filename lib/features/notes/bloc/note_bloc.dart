import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../services/note_service.dart';
import '../../../core/models/note_model.dart';

part 'note_event.dart';
part 'note_state.dart';

class NoteBloc extends Bloc<NoteEvent, NoteState> {
  final NoteService _noteService = NoteService();

  NoteBloc() : super(NoteInitial()) {
    on<NoteLoadRequested>(_onNoteLoadRequested);
    on<NoteCreateRequested>(_onNoteCreateRequested);
    on<NoteUpdateRequested>(_onNoteUpdateRequested);
    on<NoteDeleteRequested>(_onNoteDeleteRequested);
  }

  Future<void> _onNoteUpdateRequested(
    NoteUpdateRequested event,
    Emitter<NoteState> emit,
  ) async {
    try {
      final updatedNote = await _noteService.updateNote(
        id: event.id,
        noteText: event.noteText,
        audioTimestamp: event.audioTimestamp,
        pageNumber: event.pageNumber,
      );

      if (state is NoteLoaded) {
        final currentState = state as NoteLoaded;
        final updatedNotes = currentState.notes.map((note) {
          return note.id == event.id ? updatedNote : note;
        }).toList()
          ..sort(_compareNotes);
        emit(NoteLoaded(updatedNotes));
      }
    } catch (e) {
      emit(NoteError(e.toString()));
    }
  }

  Future<void> _onNoteLoadRequested(
    NoteLoadRequested event,
    Emitter<NoteState> emit,
  ) async {
    emit(NoteLoading());
    try {
      List<NoteModel> notes = [];
      if (event.audioId != null) {
        notes = await _noteService.getNotesByAudio(event.audioId!);
      } else if (event.pdfId != null) {
        notes = await _noteService.getNotesByPdf(event.pdfId!);
      }
      emit(NoteLoaded(notes));
    } catch (e) {
      emit(NoteError(e.toString()));
    }
  }

  Future<void> _onNoteCreateRequested(
    NoteCreateRequested event,
    Emitter<NoteState> emit,
  ) async {
    try {
      final note = await _noteService.createNote(
        audioId: event.audioId,
        pdfId: event.pdfId,
        noteText: event.noteText,
        audioTimestamp: event.audioTimestamp,
        pageNumber: event.pageNumber,
      );
      if (state is NoteLoaded) {
        final currentState = state as NoteLoaded;
        final updatedNotes = [...currentState.notes, note]
          ..sort(_compareNotes);
        emit(NoteLoaded(updatedNotes));
      } else {
        add(NoteLoadRequested(audioId: event.audioId, pdfId: event.pdfId));
      }
    } catch (e) {
      emit(NoteError(e.toString()));
    }
  }

  Future<void> _onNoteDeleteRequested(
    NoteDeleteRequested event,
    Emitter<NoteState> emit,
  ) async {
    try {
      await _noteService.deleteNote(event.id);
      if (state is NoteLoaded) {
        final currentState = state as NoteLoaded;
        emit(NoteLoaded(
          currentState.notes.where((note) => note.id != event.id).toList(),
        ));
      }
    } catch (e) {
      emit(NoteError(e.toString()));
    }
  }

  int _compareNotes(NoteModel a, NoteModel b) {
    if (a.audioTimestamp != null && b.audioTimestamp != null) {
      return a.audioTimestamp!.compareTo(b.audioTimestamp!);
    }
    if (a.pageNumber != null && b.pageNumber != null) {
      return a.pageNumber!.compareTo(b.pageNumber!);
    }
    return a.createdAt.compareTo(b.createdAt);
  }
}

