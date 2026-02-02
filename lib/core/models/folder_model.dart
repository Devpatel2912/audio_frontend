import 'package:equatable/equatable.dart';

class FolderModel extends Equatable {
  final int id;
  final String name;
  final String type;
  final DateTime createdAt;

  const FolderModel({
    required this.id,
    required this.name,
    this.type = 'audio',
    required this.createdAt,
  });

  factory FolderModel.fromJson(Map<String, dynamic> json) {
    return FolderModel(
      id: json['id'] is int ? json['id'] as int : 0,
      name: json['name'] is String ? json['name'] as String : 'Unnamed Folder',
      type: json['folder_type'] is String ? json['folder_type'] as String : 'audio',
      createdAt: json['created_at'] is String
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'folder_type': type,
      'created_at': createdAt.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [id, name, createdAt];
}
