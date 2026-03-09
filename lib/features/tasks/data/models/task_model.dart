import '../../domain/entities/task_entity.dart';

class TaskModel extends TaskEntity {
  const TaskModel({required super.id, required super.title, super.isCompleted});

  factory TaskModel.fromJson(String id, Map<String, dynamic> json) {
    return TaskModel(
      id: id,
      title: json['title'] ?? '',
      isCompleted: json['isCompleted'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {'title': title, 'isCompleted': isCompleted};
  }
}

