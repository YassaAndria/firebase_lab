class TaskModel {
  String id;
  String title;
  String? description;
  bool isCompleted;

  TaskModel({
    required this.id,
    required this.title,
    required this.isCompleted,
    this.description,
  });
}