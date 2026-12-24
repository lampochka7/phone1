class TaskItem {
  final int? id;
  final String title;
  final String description;
  final bool done;
  final DateTime createdAt;

  const TaskItem({
    this.id,
    required this.title,
    required this.description,
    required this.done,
    required this.createdAt,
  });

  TaskItem copyWith({int? id, String? title, String? description, bool? done, DateTime? createdAt}) {
    return TaskItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      done: done ?? this.done,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'description': description,
        'done': done ? 1 : 0,
        'created_at': createdAt.toIso8601String(),
      };

  factory TaskItem.fromMap(Map<String, dynamic> map) => TaskItem(
        id: map['id'] as int?,
        title: map['title'] as String,
        description: (map['description'] ?? '') as String,
        done: (map['done'] as int) == 1,
        createdAt: DateTime.parse(map['created_at'] as String),
      );
}
