import 'package:equatable/equatable.dart';

class AudioModel extends Equatable {
  final int id;
  final String title;
  final String audioFile;
  final double duration;
  final double lastPlayedPosition;
  final int? folderId;
  final int userId;
  final DateTime createdAt;

  const AudioModel({
    required this.id,
    required this.title,
    required this.audioFile,
    required this.duration,
    required this.lastPlayedPosition,
    this.folderId,
    required this.userId,
    required this.createdAt,
  });

  factory AudioModel.fromJson(Map<String, dynamic> json) {
    return AudioModel(
      id: json['id'] is int ? json['id'] as int : 0,
      title: json['title'] is String ? json['title'] as String : 'No Title',
      audioFile:
          json['audio_file'] is String ? json['audio_file'] as String : '',
      duration: (json['duration'] as num?)?.toDouble() ?? 0.0,
      lastPlayedPosition:
          (json['last_played_position'] as num?)?.toDouble() ?? 0.0,
      folderId: json['folder'] as int?,
      userId: json['user'] is int ? json['user'] as int : 0,
      createdAt: json['created_at'] is String
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'audio_file': audioFile,
      'duration': duration,
      'last_played_position': lastPlayedPosition,
      'folder': folderId,
      'user': userId,
      'created_at': createdAt.toIso8601String(),
    };
  }

  AudioModel copyWith({
    int? id,
    String? title,
    String? audioFile,
    double? duration,
    double? lastPlayedPosition,
    int? folderId,
    int? userId,
    DateTime? createdAt,
  }) {
    return AudioModel(
      id: id ?? this.id,
      title: title ?? this.title,
      audioFile: audioFile ?? this.audioFile,
      duration: duration ?? this.duration,
      lastPlayedPosition: lastPlayedPosition ?? this.lastPlayedPosition,
      folderId: folderId ?? this.folderId,
      userId: userId ?? this.userId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        audioFile,
        duration,
        lastPlayedPosition,
        folderId,
        userId,
        createdAt,
      ];
}

