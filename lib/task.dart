class Task {
  String title;
  DateTime date;
  String priority;
  bool completed;

  Task({
    required this.title,
    required this.date,
    required this.priority,
    required this.completed,
  });
}

// This list temporarily stores sample tasks while the app is running.
List<Task> tasks = [
  Task(
    title: 'Finish mobile app assignment',
    date: DateTime(2026, 12, 2),
    priority: 'High',
    completed: false,
  ),
  Task(
    title: 'Review lecture notes',
    date: DateTime(2026, 12, 3),
    priority: 'Medium',
    completed: false,
  ),
  Task(
    title: 'Buy groceries',
    date: DateTime(2026, 12, 1),
    priority: 'Low',
    completed: true,
  ),
  Task(
    title: 'Prepare for CSCI410 quiz',
    date: DateTime(2026, 12, 5),
    priority: 'High',
    completed: false,
  ),
  Task(
    title: 'Call a friend',
    date: DateTime(2026, 12, 4),
    priority: 'Low',
    completed: true,
  ),
  Task(
    title: 'Call a friend 2',
    date: DateTime(2026, 12, 4),
    priority: 'Low',
    completed: true,
  ),
];
