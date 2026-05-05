import 'package:flutter/material.dart';
import 'package:habeo_app/models/task.dart';
import 'package:habeo_app/screens/notifications_screen.dart';
import 'package:habeo_app/screens/settings_screen.dart';
import 'package:habeo_app/utils/task_manager.dart';
import 'package:habeo_app/widgets/calendar_section.dart';
import 'package:habeo_app/widgets/hero_section.dart';
import 'package:habeo_app/widgets/progress_section.dart';
import 'package:habeo_app/widgets/quote_section.dart';
import 'package:habeo_app/widgets/resume_session.dart';
import 'package:habeo_app/widgets/start_focus_session.dart';
import 'package:habeo_app/widgets/tasks_section.dart';
import 'package:habeo_app/utils/spacing.dart';
import 'package:habeo_app/widgets/notification_popups.dart'; // UNSUSED
import 'package:habeo_app/models/notification_model.dart'; // UNSUSED

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final TextEditingController taskController = TextEditingController();
  PriorityLabel selectedPriority = PriorityLabel.medium;
  DateTime? dueDate;
  TaskStatus selectedStatus = TaskStatus.ongoing;

  Future<void> pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      setState(() {
        dueDate = picked;
      });
    }
  }

  void resetTaskInputs() {
    taskController.clear();

    setState(() {
      selectedPriority = PriorityLabel.medium;
      dueDate = null;
      selectedStatus = TaskStatus.ongoing;
    });
  }

  void closeDialog() {
    Navigator.pop(context);
    resetTaskInputs();
  }

  void refreshUI() {
    setState(() {});
  }

  @override
  void dispose() {
    taskController.dispose();
    super.dispose();
  }

  void showAddTaskDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Task'),

          content: SingleChildScrollView(
            // NOTE: Used to remove the "BOTTOM OVERFLOWED BY XX PIXELS" when typing on the task title
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: taskController,
                  decoration: const InputDecoration(hintText: 'Enter task:'),
                ),

                Spacing(height: 12),

                Center(
                  child: DropdownMenu<PriorityLabel>(
                    inputDecorationTheme: InputDecorationTheme(
                      filled: true,
                      fillColor: Color(0xFFEAE9FF),

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),

                    initialSelection: selectedPriority,

                    onSelected: (value) {
                      setState(() {
                        selectedPriority = value!;
                      });
                    },

                    dropdownMenuEntries: PriorityLabel.values.map((value) {
                      return DropdownMenuEntry(
                        value: value,
                        label: formatEnum(value),
                      );
                    }).toList(),
                  ),
                ),

                Spacing(height: 12),

                GestureDetector(
                  onTap: pickDate,
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    decoration: BoxDecoration(
                      color: Color(0xFFEAE9FF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      dueDate == null
                          ? 'Select due date'
                          : '${dueDate!.year}-${dueDate!.month}-${dueDate!.day}',
                    ),
                  ),
                ),

                Spacing(height: 12),

                Center(
                  child: DropdownMenu<TaskStatus>(
                    initialSelection: selectedStatus,

                    onSelected: (value) {
                      setState(() {
                        selectedStatus = value!;
                      });
                    },

                    dropdownMenuEntries: TaskStatus.values.map((value) {
                      return DropdownMenuEntry(
                        value: value,
                        label: formatEnum(value),
                      );
                    }).toList(),

                    inputDecorationTheme: InputDecorationTheme(
                      filled: true,
                      fillColor: Color(0xFFEAE9FF),

                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          actions: [
            TextButton(
              onPressed: () {
                closeDialog();
              },
              child: const Text('Cancel'),
            ),

            ElevatedButton(
              onPressed: () async {
                String id = DateTime.now().toString();
                String title = taskController.text;
                DateTime createdAt = DateTime.now();

                if (taskController.text.trim().isEmpty) return;

                final task = Task(
                  id: id,
                  title: title,
                  dueDate: dueDate,
                  priority: selectedPriority,
                  status: selectedStatus,
                  createdAt: createdAt,
                );

                await taskManager.addTask(task);

                setState(() {});
                closeDialog();
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void showEditTaskDialog(Task task) {
    taskController.text = task.title;
    selectedPriority = task.priority;
    dueDate = task.dueDate;
    selectedStatus = task.status;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Task'),

          content: Column(
            children: [
              TextField(
                controller: taskController,
                decoration: const InputDecoration(hintText: 'Enter task'),
              ),

              Spacing(height: 12),

              DropdownMenu<PriorityLabel>(
                initialSelection: selectedPriority,
                onSelected: (value) {
                  setState(() {
                    selectedPriority = value!;
                  });
                },
                dropdownMenuEntries: PriorityLabel.values.map((e) {
                  return DropdownMenuEntry(value: e, label: formatEnum(e));
                }).toList(),
              ),

              Spacing(height: 12),

              GestureDetector(
                onTap: pickDate,
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    dueDate == null
                        ? 'Select due date'
                        : '${dueDate!.year}-${dueDate!.month}-${dueDate!.day}',
                  ),
                ),
              ),

              Spacing(height: 12),

              DropdownMenu<TaskStatus>(
                initialSelection: selectedStatus,

                onSelected: (value) {
                  setState(() {
                    selectedStatus = value!;
                  });
                },
                dropdownMenuEntries: TaskStatus.values.map((value) {
                  return DropdownMenuEntry(
                    value: value,
                    label: formatEnum(value),
                  );
                }).toList(),
              ),
            ],
          ),

          actions: [
            TextButton(
              onPressed: () {
                closeDialog();
              },
              child: const Text('Cancel'),
            ),

            ElevatedButton(
              onPressed: () async {
                task.title = taskController.text;
                task.priority = selectedPriority;
                task.dueDate = dueDate;
                task.status = selectedStatus;

                await task.save();

                closeDialog();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF7F6FF),
      appBar: AppBar(
        title: Text(
          'Habeo',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w500,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            iconSize: 28,
            color: Theme.of(context).colorScheme.primary,
            onPressed: () {
              // apply logic when pressed | search
            },
          ),
          IconButton(
            icon: const Icon(Icons.notifications),
            iconSize: 28,
            color: Theme.of(context).colorScheme.primary,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => NotificationsScreen(),)
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            iconSize: 28,
            color: Theme.of(context).colorScheme.primary,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => SettingsScreen()),
              );
            },
          ),
        ],
      ),

      body: SingleChildScrollView(
        child: Column(
          children: [
            HeroSection(),
            Spacing(height: 15),
            QuoteSection(),
            Spacing(height: 15),
            CalendarSection(),
            Spacing(height: 15),
            ProgressSection(),
            Spacing(height: 15),
            ResumeSession(), // only show if con is true
            Spacing(height: 15),
            TasksSection(
              onTaskTap: (task) {
                showEditTaskDialog(task);
              },
              onUpdate: refreshUI,
            ),
            Spacing(height: 5),
            StartFocusSession(),
            Spacing(height: 30),
          ],
        ),
      ),

      floatingActionButton: SizedBox(
        height: 50,
        width: 50,
        child: FloatingActionButton(
          shape: CircleBorder(),
          onPressed: () {
            showAddTaskDialog();
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
