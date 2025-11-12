class ToDo {
  final int? id;
  final int userId;
  final String title;
  final String? description;
  final bool isDone;
  final DateTime? dueDate;

  ToDo({this.id, required this.userId, required this.title, this.description, this.isDone = false, this.dueDate});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'description': description,
      'isDone': isDone ? 1 : 0,
      'dueDate': dueDate?.millisecondsSinceEpoch,
    };
  }

  factory ToDo.fromMap(Map<String, dynamic> map) => ToDo(
    id: map['id'],
    userId: map['userId'],
    title: map['title'],
    description: map['description'],
    isDone: map['isDone'] == 1,
    dueDate: map['dueDate'] != null ? DateTime.fromMillisecondsSinceEpoch(map['dueDate']) : null,
  );
}

