import 'package:flutter/material.dart';
<<<<<<< HEAD
=======
import '../controllers/task_selection_controller.dart';
import '../controllers/timer_controller.dart';
import '../models/task_model.dart';
import './break_session_screen.dart';
import '../screens/settings_screen.dart';
import '../widgets/square.dart';
>>>>>>> sessions

class FocusSessionScreen extends StatefulWidget {
  const FocusSessionScreen({super.key});

  @override
  State<FocusSessionScreen> createState() => _FocusSessionScreenState();
}

class _FocusSessionScreenState extends State<FocusSessionScreen> {
<<<<<<< HEAD
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Focus Session',
=======
  final timerCtrlr = TimerController.instance;
  final taskCtrlr = TaskSelectionController.instance;

  bool sessionStarted = false;

  // -- TEMPORARY TASK LIST --------
  final List<String> tempTasks = ['Review Mathematics', 'Practice Speech', 'Research Assignment', 'Advance Study', 'Take A Dump'];
  final TextEditingController taskInput = TextEditingController();
  // --------------------------------

  @override
  void initState() {
    super.initState();

    timerCtrlr.resetFocus();
    taskCtrlr.clearTasks(); 
  }

  void start() {
    setState(() {
      sessionStarted = true;
    });

    timerCtrlr.startTimer(()=>setState(() {}), onFinish);
  }

  void onFinish() {
    timerCtrlr.pauseTimer();
    timerCtrlr.isFocus =  false;
    
    setState(() {
      sessionStarted = false;
    });

    bool longBreak = timerCtrlr.cycle == 3;  // NOTE: longBreak will be true if cycle[3]
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BreakSessionScreen(isLong: longBreak),),
      ).then((_) {
        setState(() {});              
      }
    );
  }

  void sessionPause() {
    timerCtrlr.pauseTimer();

    setState(() {
      sessionStarted = false;
    });

    if (timerCtrlr.isFocus) {
      timerCtrlr.resetFocus();
    } else {
      timerCtrlr.nextCycle();
      timerCtrlr.resetFocus();
    }

    setState(() {});
  }


void endSessionEarly() {    // NOTE: End when all selected tasks are completed.
  timerCtrlr.pauseTimer();

  setState(() {
    sessionStarted = false;
  });

  timerCtrlr.isFocus = false;

  bool longBreak = timerCtrlr.cycle == 3;

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => BreakSessionScreen(isLong: longBreak),
    ),).then((_) {
      setState(() {});
    });
  }


  void openTaskDialog() async {
  final result = await showDialog<List<String>>(
    context: context,
    builder: (context) {
      List<String> tempSelected = List.from(taskCtrlr.tasks);

      return StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text("Select Tasks"),
            content: SizedBox(
              height: 250,
              width: double.maxFinite,
              child: ListView.builder(
                itemCount: tempTasks.length,
                itemBuilder: (context, index) {
                  final task = tempTasks[index];
                  final isSelected = tempSelected.contains(task);

                  return CheckboxListTile(
                    value: isSelected,
                    title: Text(task),
                    onChanged: (value) {
                      setStateDialog(() {
                        if (value == true) {
                          tempSelected.add(task);
                        } else {
                          tempSelected.remove(task);
                        }
                      });
                    },
                  );
                },
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, tempSelected),
                child: const Text("OK"),
              ),
            ],
          );
        },
      );
    },
  );

  if (result != null) {
    taskCtrlr.setTasks(result); // NOTE: This triggers UI update automatically
  }
}

  @override
  Widget build(BuildContext context) {

    final pending = taskCtrlr.tasks
      .where((t) => t.status == TaskStatus.pending)
      .toList();

    final completed = taskCtrlr.tasks
        .where((t) => t.status == TaskStatus.completed)
        .toList();

    final cancelled = taskCtrlr.tasks
        .where((t) => t.status == TaskStatus.cancelled)
        .toList();
    
    return Scaffold(
      backgroundColor: Color(0xFFF7F6FF),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 40),

            Text(
              "Session ${timerCtrlr.cycle + 1} of 4",
              style: TextStyle(
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 10),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (i) {
                return Container(
                  margin: EdgeInsets.symmetric(horizontal: 4),
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < timerCtrlr.cycle ? Colors.white: Colors.grey,
                  ),
                );
              }),
            ),
            
            const SizedBox(height:40),

            Container(
              height: 125,
              width: 250,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Color(0xFFFFFFFF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                timerCtrlr.formatTimer(),
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 10),

            Text(
              "FOCUS SESSION",
              style: TextStyle(
                fontSize: 16,
                color: Color(0xFF6E6A8A),
              ),
            ),

            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      if (timerCtrlr.isRunning) {
                        timerCtrlr.pauseTimer();
                      } else {
                        start();
                      }
                    });
                  },
                  child: Text(
                    timerCtrlr.isRunning ? "Pause" : "Start",
                  ),
                ),

                const SizedBox(width: 10),

                ElevatedButton(
                  onPressed: sessionPause,
                  child: const Text("Cancel"),
                ),
              ],
            ),
            
            const SizedBox(height: 20),

            if (!sessionStarted)
              AnimatedBuilder(
                animation: taskCtrlr,
                builder: (context, _) {
                  return GestureDetector(
                    onTap: openTaskDialog,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Text(
                        taskCtrlr.tasks.isEmpty ? "Choose Task/s" : taskCtrlr.tasks.map((t) => t.title).join(", "),
                      ),
                    ),
                  );
                },
              ),

            if (sessionStarted)
              AnimatedBuilder(
                animation: taskCtrlr,
                builder: (context, _) {
                  if (taskCtrlr.tasks.isEmpty) return const SizedBox();

                  return Padding(
                    padding: const EdgeInsets.all(10),
                    child: Container(
                        child: Text(
                          "Currently focusing on: ${taskCtrlr.currentTask?.title ?? "No task"}",
                          style: const TextStyle(
                            fontSize: 14, 
                            color: Colors.black54),
                      ),
                    ),
                  );
                },
              ),

            if (sessionStarted && taskCtrlr.tasks.isNotEmpty)
              Expanded(
                child: ListView(
                  children: [
                    ...buildSection("Pending", pending),
                    ...buildSection("Completed", completed),
                    ...buildSection("Cancelled", cancelled),
                  ],
                ),
              ),
                            
            const SizedBox(height: 20), // tempo spacing

            // TEMPORARY SETTING BUTTON -> USED FOR ACCESSING ------------------
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                ).then((_) => setState(() {}));
              },
              child: const Text("Settings"),
            ),
          ]
>>>>>>> sessions
        ),
      ),
    );
  }
<<<<<<< HEAD
}
=======

  List<Widget> buildSection(String title, List<Task> tasks) {
    if (tasks.isEmpty) return [];

    return [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.black54,
          ),
        ),
      ),
      ...tasks.map(buildTaskTile),
    ];
  }

  Widget _buildActionButton(Task task) {
    switch (task.status) {
      case TaskStatus.pending:
        return const SizedBox();

      case TaskStatus.completed:
      case TaskStatus.cancelled:
        return IconButton(
          icon: const Icon(Icons.undo),
          onPressed: () {
            taskCtrlr.undoTask(task);
            setState(() {});
          },
        );
    }
  }

  Widget buildTaskTile(Task task) {
    return Dismissible(
      key: ValueKey(task),

      background: Container(
        color: Colors.red,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        child: const Icon(Icons.close, color: Colors.white),
      ),

      secondaryBackground: Container(
        color: Colors.green,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.check, color: Colors.white),
      ),

      confirmDismiss: (direction) async {
        if (direction == DismissDirection.endToStart) {
          taskCtrlr.completeTask(task);
        } else {
          taskCtrlr.cancelTask(task);
        }

        setState(() {});
        return false;  // NOTE: This prevents the widget from being removed
      },

      child: GestureDetector(
        onLongPress: () {
          taskCtrlr.undoTask(task);
          setState(() {});
        },
        
        child: SquareWidget(
          child: task.title,
          color: _getColor(task),
          trailing: _buildActionButton(task), // NOTE: This is for undo button
        ),
      ),
    );
  }

  Color _getColor(Task task) {
    switch (task.status) {
      case TaskStatus.completed:
      case TaskStatus.cancelled:
        return Colors.grey.shade300;
      default:
        return Colors.white;  // MAKE THIS DIFFERENT PURPLE 
    }
  }
}

/*class FocusSessionScreen extends StatelessWidget {
  const FocusSessionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[300],
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(height:80),

            Container(
              height: 150,
              width: 300,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(50),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey,
                    offset: Offset(4.0, 4.0),
                    blurRadius: 15.0,
                    spreadRadius: 1.0
                  ),
                  BoxShadow(
                    color: Colors.white,
                    offset: Offset(-4.0, -4.0),
                    blurRadius: 15.0,
                    spreadRadius: 1.0
                  ),
                ]
              ),
            ),

            SizedBox(height: 30),

            Text(
              "Session 2 of 4",
              style: TextStyle(
                color: Colors.white,
                fontSize: 15,
              ),
            ),

            SizedBox(height: 10),
            
            Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (int i = 0; i < 4; i++) ...[
                    Container(
                      height: 8,
                      width: 8,
                      decoration: BoxDecoration(
                        color: i < 2 ? Colors.white : Colors.grey,
                        shape: BoxShape.circle,
                      ),
                    ),
                    if (i != 3) const SizedBox(width: 6),
                  ]
                ],
              ),
            ),
          ]
        ),
      ), 
    );
  }
}
*/
>>>>>>> sessions
