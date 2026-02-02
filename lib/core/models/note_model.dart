import 'package:equatable/equatable.dart';

class NoteModel extends Equatable {
  final int id;
  final int? audioId;
  final int? pdfId;
  final String noteText;
  final double? audioTimestamp;
  final int? pageNumber;
  final DateTime createdAt;

  const NoteModel({
    required this.id,
    this.audioId,
    this.pdfId,
    required this.noteText,
    this.audioTimestamp,
    this.pageNumber,
    required this.createdAt,
  });

  factory NoteModel.fromJson(Map<String, dynamic> json) {
    return NoteModel(
      id: json['id'] is int ? json['id'] as int : 0,
      audioId: json['audio'] as int?,
      pdfId: json['pdf'] as int?,
      noteText: json['note_text'] is String ? json['note_text'] as String : '',
      audioTimestamp: (json['audio_timestamp'] as num?)?.toDouble(),
      pageNumber: json['page_number'] as int?,
      createdAt: json['created_at'] is String
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'audio': audioId,
      'pdf': pdfId,
      'note_text': noteText,
      'audio_timestamp': audioTimestamp,
      'page_number': pageNumber,
      'created_at': createdAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [id, audioId, pdfId, noteText, audioTimestamp, pageNumber, createdAt];
}
