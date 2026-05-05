import 'package:flutter/material.dart';
import 'package:habeo_app/models/task.dart';
import 'package:habeo_app/screens/notifications_screen.dart';
import 'package:habeo_app/screens/settings_screen.dart';
import 'package:habeo_app/screens/task_history_screen.dart';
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
import 'package:intl/intl.dart'; 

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

  // DEBUGGER DATE
  void printTasks() {
  for (var task in taskManager.tasks) {
    debugPrint('${task.title} - ${task.createdAt}');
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

  // ADD TASK DIALOG ──────────────────────────────────────────────────────────────
              
  void showAddTaskDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
          return AlertDialog(
            backgroundColor: Color(0xFFFFFFFF), // SWITCH FOR DARK MODE
            title: const Text(
              'Add Task',
              style: TextStyle(
                color: Color(0xFF6C63FF),
              )),   
            
            content: SingleChildScrollView(
              // NOTE: Used to remove the "BOTTOM OVERFLOWED BY XX PIXELS" when typing on the task title
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [

                  // TEXT FIELD  ──────────────────────────────────────────────────────────────
                  
                  TextField(
                    controller: taskController,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Color(0xFF1E1B4B), 
                    ),

                    decoration: const InputDecoration(
                      hintText: 'Enter task:',
                    ),
                  ),
              
                  Spacing(height: 12),

                  // PRIORITY LEVEL  ──────────────────────────────────────────────────────────────
                  
                  DropdownMenu<PriorityLabel>(
                    width: 200,

                    menuStyle: MenuStyle(
                      backgroundColor: WidgetStateProperty.all(
                        Colors.white, // bg of drop down
                      ),
                      shape: WidgetStateProperty.all(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  
                    inputDecorationTheme: InputDecorationTheme(
                      filled: true,
                      fillColor: Color(0xFFF7F6FF), // bg of menu
                  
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
              
                  Spacing(height: 12),

                  // DATE PICKER  ──────────────────────────────────────────────────────────────
                  
                  GestureDetector(
                    onTap: () async {
                      DateTime? picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2030),
                      );

                      if (picked != null) {
                        setState(() => dueDate = picked);
                      }
                    },

                    child: Container(
                      height: 55,
                      width: 200,
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Color(0xFFF7F6FF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        dueDate == null
                            ? 'Select due date'
                            : DateFormat('MMM dd, yyyy').format(dueDate!),
                            style: TextStyle(
                              fontSize: 16,
                            ),
                      ),
                    ),
                  ),
              
                  Spacing(height: 12),

                  // TASK STATUS  ──────────────────────────────────────────────────────────────
              
                  DropdownMenu<TaskStatus>(
                    width: 200,

                    menuStyle: MenuStyle(
                      backgroundColor: WidgetStateProperty.all(
                        Colors.white, // bg of drop down
                      ),
                      shape: WidgetStateProperty.all(
                        RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),

                    inputDecorationTheme: InputDecorationTheme(
                      filled: true,
                      fillColor: Color(0xFFF7F6FF), // bg of menu
                              
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),

                    initialSelection: selectedStatus,

                    onSelected: (value) {
                      setState(() {
                        selectedStatus = value!;
                      });
                    },
                    
                    dropdownMenuEntries: TaskStatus.values
                    .where((status) => status != TaskStatus.completed)
                    .map((status) {
                      return DropdownMenuEntry(
                        value: status,
                        label: formatEnum(status),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          
            actions: [

              // CANCEL BUTTON ──────────────────────────────────────────────────────────────
            
              TextButton(
                onPressed: () {
                  closeDialog();
                },
                child: const Text('Cancel'),
              ),

              // ADD BUTTON ──────────────────────────────────────────────────────────────
            
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFFF7F6FF),
                ),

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

                  printTasks(); // DEBUG DATE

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
      },
    );
  }

  // EDIT TASK DIALOG ──────────────────────────────────────────────────────────────
              
  void showEditTaskDialog(Task task) {
    taskController.text = task.title;
    selectedPriority = task.priority;
    dueDate = task.dueDate;
    selectedStatus = task.status;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder:(context, setState) {
            return AlertDialog(
              title: const Text(
                'Edit Task',
                style: TextStyle(
                  color: Color(0xFF1E1B4B),
                  )
                ),

              content: SingleChildScrollView(
                child: Column(
                  children: [
                    
                    // TEXT FIELD ──────────────────────────────────────────────────────────────
                    TextField(
                      controller: taskController,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Color(0xFF1E1B4B), 
                      ),
                      
                      decoration: const InputDecoration(
                        hintText: 'Enter new title',
                        hintStyle: TextStyle(
                          color: Color(0xFF1E1B4B),
                        ),
                      ),
                    ),
                
                    Spacing(height: 12),

                    // PRIORITY LEVEL ──────────────────────────────────────────────────────────────
                    
                    DropdownMenu<PriorityLabel>(
                      width: 200,

                      textStyle: TextStyle(
                        fontSize: 16,
                        color: Color(0xFF1E1B4B),
                      ),

                      menuStyle: MenuStyle(
                        backgroundColor: WidgetStateProperty.all(
                          Colors.white, // bg of drop down
                        ),
                        shape: WidgetStateProperty.all(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      
                      inputDecorationTheme: InputDecorationTheme(
                        filled: true,
                        fillColor: Color(0xFFF7F6FF), // bg of menu
                    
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
                      dropdownMenuEntries: PriorityLabel.values.map((e) {
                        return DropdownMenuEntry(value: e, label: formatEnum(e));
                      }).toList(),
                    ),
                
                    Spacing(height: 12),

                    // DATE PICKER ──────────────────────────────────────────────────────────────
                    
                    GestureDetector(
                        onTap: () async {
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
                      },
          
                      child: Container(
                        height: 55,
                        width: 200,
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Color(0xFFF7F6FF),
                          borderRadius: BorderRadius.circular(12),  
                        ),
                        child: Text(
                          dueDate == null
                              ? 'Select due date'
                              : DateFormat('MMM dd, yyyy').format(dueDate!),
                              style: TextStyle(
                                fontSize: 16,
                                color: Color(0xFF1E1B4B),
                              )
                        ),
                      ),
                    ),
                
                    Spacing(height: 12),

                    // TASK STATUS ──────────────────────────────────────────────────────────────
                    
                    DropdownMenu<TaskStatus>(
                      width: 200,

                      textStyle: TextStyle(
                        fontSize: 16,
                        color: Color(0xFF1E1B4B),
                      ),

                      menuStyle: MenuStyle(
                        backgroundColor: WidgetStateProperty.all(
                          Colors.white, // bg of drop down
                        ),
                        shape: WidgetStateProperty.all(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),

                      inputDecorationTheme: InputDecorationTheme(
                        filled: true,
                        fillColor: Color(0xFFF7F6FF), // bg of menu
                                
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),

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
              ),
              
              actions: [

                // CANCEL BUTTON ──────────────────────────────────────────────────────────────
                TextButton(
                  onPressed: () {
                    closeDialog();
                  },
                  child: const Text('Cancel'),
                ),
                
                // SAVE BUTTON ──────────────────────────────────────────────────────────────
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFFF7F6FF),
                  ),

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
      },
    );
  }

  // DASHBOARD INTERFACE ──────────────────────────────────────────────────────────────
              
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFf7f6ff),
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
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => TaskHistoryScreen()),
              );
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
            Spacing(height: 15),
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
