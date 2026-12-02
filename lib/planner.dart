import 'package:flutter/material.dart';

import 'add_task.dart';
import 'task.dart';

class PlannerPage extends StatefulWidget {
  const PlannerPage({super.key});

  @override
  State<PlannerPage> createState() => _PlannerPageState();
}

class _PlannerPageState extends State<PlannerPage> {
  String selectedFilter = 'Today';

  List<Task> filterTasks() {
    DateTime today = DateUtils.dateOnly(DateTime.now());
    List<Task> visible = [];

    // Compare calendar dates so the due time does not change the filter.
    for (Task task in tasks) {
      DateTime dueDay = DateUtils.dateOnly(task.date);

      if (task.completed) {
        if (selectedFilter == 'Done') {
          visible.add(task);
        }
      } else if (selectedFilter == 'Today' && dueDay == today) {
        visible.add(task);
      } else if (selectedFilter == 'Upcoming' && dueDay.isAfter(today)) {
        visible.add(task);
      } else if (selectedFilter == 'Overdue' && dueDay.isBefore(today)) {
        visible.add(task);
      }
    }
    return visible;
  }

  Color getPriorityColor(String priority) {
    if (priority == 'High') {
      return Colors.red;
    } else if (priority == 'Medium') {
      return Colors.orange;
    }
    return Colors.green;
  }

  String formatDateTime(DateTime date) {
    String month = date.month.toString().padLeft(2, '0');
    String day = date.day.toString().padLeft(2, '0');
    String hour = date.hour.toString().padLeft(2, '0');
    String minute = date.minute.toString().padLeft(2, '0');

    return '$month/$day/${date.year} at $hour:$minute';
  }

  Future<void> openTaskForm({Task? task}) async {
    bool? taskWasSaved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => AddTaskPage(task: task)),
    );

    if (taskWasSaved == true && mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    List<Task> shownTasks = filterTasks();
    List<String> filters = ['Today', 'Upcoming', 'Done', 'Overdue'];
    List<Widget> filterChips = [];
    for (String filter in filters) {
      bool isSelected = selectedFilter == filter;
      Color labelColor = Colors.black87;
      if (isSelected) {
        labelColor = Colors.white;
      }
      filterChips.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: ChoiceChip(
            label: Text(filter, style: TextStyle(color: labelColor)),
            selected: isSelected,
            onSelected: (selected) {
              setState(() {
                selectedFilter = filter;
              });
            },
          ),
        ),
      );
    }

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: filterChips),
            ),
          ),
          Expanded(
            child: shownTasks.isEmpty
                ? const Center(child: Text('No tasks in this section'))
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 80),
                    itemCount: shownTasks.length,
                    itemBuilder: (context, index) {
                      Task task = shownTasks[index];

                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: Row(
                          children: [
                            Checkbox(
                              value: task.completed,
                              onChanged: (value) {
                                setState(() {
                                  task.completed = value ?? false;
                                });
                              },
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    task.title,
                                    style: TextStyle(
                                      fontSize: 16,
                                      decoration: task.completed
                                          ? TextDecoration.lineThrough
                                          : TextDecoration.none,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text('Due: ${formatDateTime(task.date)}'),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Priority: ${task.priority}',
                                    style: TextStyle(
                                      color: getPriorityColor(task.priority),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    task.completed
                                        ? 'Completed'
                                        : 'Not completed',
                                    style: TextStyle(
                                      color: task.completed
                                          ? Colors.green
                                          : Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 36,
                                minHeight: 36,
                              ),
                              icon: const Icon(Icons.edit),
                              tooltip: 'Edit task',
                              onPressed: () {
                                openTaskForm(task: task);
                              },
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 36,
                                minHeight: 36,
                              ),
                              icon: const Icon(Icons.delete),
                              tooltip: 'Delete task',
                              onPressed: () {
                                setState(() {
                                  tasks.remove(task);
                                });
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: openTaskForm,
        child: const Icon(Icons.add),
      ),
    );
  }
}
