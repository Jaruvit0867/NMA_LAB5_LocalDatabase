class Note {
  final int? id;
  final String title;
  final String content;
  final DateTime createdAt;
  final DateTime? deadline;
  final DateTime? updatedAt;
  List<Tag> tags;

  Note({
    this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    this.deadline,
    this.updatedAt,
    List<Tag>? tags,
  }) : tags = tags ?? [];

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'deadline': deadline?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'],
      title: map['title'],
      content: map['content'],
      createdAt: DateTime.parse(map['createdAt']),
      deadline: map['deadline'] != null
          ? DateTime.parse(map['deadline'])
          : null,
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'])
          : null,
    );
  }

  Note copyWith({
    int? id,
    String? title,
    String? content,
    DateTime? createdAt,
    DateTime? deadline,
    DateTime? updatedAt,
    List<Tag>? tags,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      deadline: deadline ?? this.deadline,
      updatedAt: updatedAt ?? this.updatedAt,
      tags: tags ?? this.tags,
    );
  }
}

class Tag {
  final int? id;
  final String name;
  final int color;

  Tag({this.id, required this.name, this.color = 0xFF2196F3});

  Map<String, dynamic> toMap() {
    return {'id': id, 'name': name, 'color': color};
  }

  factory Tag.fromMap(Map<String, dynamic> map) {
    return Tag(
      id: map['id'],
      name: map['name'],
      color: map['color'] ?? 0xFF2196F3,
    );
  }
}
