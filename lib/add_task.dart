import 'package:flutter/material.dart';

import 'task.dart';

class AddTaskPage extends StatefulWidget {
  final Task? task;

  const AddTaskPage({super.key, this.task});

  @override
  State<AddTaskPage> createState() => _AddTaskPageState();
}

class _AddTaskPageState extends State<AddTaskPage> {
  final TextEditingController titleController = TextEditingController();

  DateTime selectedDate = DateTime.now();
  TimeOfDay selectedTime = TimeOfDay.now();
  String selectedPriority = 'High';

  @override
  void initState() {
    super.initState();

    // Fill the form with the current values when editing.
    Task? task = widget.task;
    if (task != null) {
      titleController.text = task.title;
      selectedDate = task.date;
      selectedTime = TimeOfDay.fromDateTime(task.date);
      selectedPriority = task.priority;
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    super.dispose();
  }

  Future<void> chooseDate() async {
    DateTime? date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (date != null && mounted) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  Future<void> chooseTime() async {
    TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: selectedTime,
    );

    if (time != null && mounted) {
      setState(() {
        selectedTime = time;
      });
    }
  }

  void saveTask() {
    String title = titleController.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a task title')),
      );
      return;
    }

    DateTime taskDate = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      selectedTime.hour,
      selectedTime.minute,
    );

    Task? task = widget.task;
    if (task == null) {
      tasks.add(
        Task(
          title: title,
          date: taskDate,
          priority: selectedPriority,
          completed: false,
        ),
      );
    } else {
      task.title = title;
      task.date = taskDate;
      task.priority = selectedPriority;
    }

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    String dateText =
        '${selectedDate.month}/${selectedDate.day}/${selectedDate.year}';

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.task == null ? 'Add Task' : 'Edit Task'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Task title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: Text('Date: $dateText')),
                TextButton(
                  onPressed: chooseDate,
                  child: const Text('Choose date'),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(child: Text('Time: ${selectedTime.format(context)}')),
                TextButton(
                  onPressed: chooseTime,
                  child: const Text('Choose time'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            DropdownButton<String>(
              value: selectedPriority,
              iconSize: 20,
              items: const [
                DropdownMenuItem(value: 'High', child: Text('High')),
                DropdownMenuItem(value: 'Medium', child: Text('Medium')),
                DropdownMenuItem(value: 'Low', child: Text('Low')),
              ],
              onChanged: (String? priority) {
                if (priority != null) {
                  setState(() {
                    selectedPriority = priority;
                  });
                }
              },
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: saveTask,
                child: const Text('Save Task'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
