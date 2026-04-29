import 'package:flutter/material.dart';
import 'package:habeo_app/controllers/task_selection_controller.dart';
import 'package:habeo_app/controllers/timer_controller.dart';
import 'package:habeo_app/screens/break_session_screen.dart';
import 'package:habeo_app/utils/spacing.dart';
import 'package:habeo_app/utils/task_manager.dart';
import 'package:habeo_app/widgets/task_card.dart';
import 'package:habeo_app/models/task.dart';

class FocusSessionScreen extends StatefulWidget {
  const FocusSessionScreen({super.key});

  @override
  State<FocusSessionScreen> createState() => _FocusSessionScreenState();
}

class _FocusSessionScreenState extends State<FocusSessionScreen> {
  final timerCtrlr = TimerController.instance;
  final taskCtrlr = TaskSelectionController.instance;

  bool sessionStarted = false;

  @override
  void initState() {
    super.initState();

    timerCtrlr.resetFocus();
  }

  void start() {
    setState(() {
      sessionStarted = true;
    });

    taskCtrlr.startSession();

    timerCtrlr.startTimer(() => setState(() {}), onFinish);
  }

  void onFinish() {
  timerCtrlr.pauseTimer();
  timerCtrlr.isFocus = false;
  bool longBreak = timerCtrlr.sessionCount == 0;
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BreakSessionScreen(isLong: longBreak),
      ),
    ).then((_) {
      setState(() {});              
    });
  }

  void sessionPause() {
    timerCtrlr.pauseTimer();

    setState(() {
      sessionStarted = false;
    });

    if (timerCtrlr.isFocus) {
      timerCtrlr.resetFocus();
    } else {
      timerCtrlr.nextSession();
      timerCtrlr.resetFocus();
    }
  }


  void endSessionEarly() {    // NOTE: End when all selected tasks are completed.
    timerCtrlr.pauseTimer();

    setState(() {
      sessionStarted = false;
    });

    timerCtrlr.isFocus = false;

    bool longBreak = timerCtrlr.sessionCount == 3;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BreakSessionScreen(isLong: longBreak),
      ),).then((_) {
        setState(() {});
      });
  }


  Future<void> openTaskDialog() async {
    final result = await showDialog<List<Task>>(
      context: context,
      builder: (context) {
        final allTasks = taskManager.tasks.where((t) => t.status != TaskStatus.completed).toList();
        List<Task> tempSelected = List.from(taskCtrlr.tasks);

        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text("Select Tasks"),
              content: SizedBox(
                height: 250,
                width: double.maxFinite,
                child: ListView.builder(
                  itemCount: allTasks.length,
                  itemBuilder: (context, index) {
                    final task = allTasks[index];
                    final isCompleted = task.status == TaskStatus.completed;
                    final isSelected = tempSelected.any((t) => t.id == task.id);

                    return CheckboxListTile(
                      value: isSelected,
                      title: Text(
                        task.title,
                        style: TextStyle(
                          color: isCompleted ? Colors.grey : null,
                        ),
                      ),
                      onChanged: isCompleted
                          ? null
                          : (value) {
                              setStateDialog(() {
                                if (value == true) {
                                  if (!tempSelected.any((t) => t.id == task.id)) {
                                    tempSelected.add(task);
                                  }
                                } else {
                                  tempSelected.removeWhere((t) => t.id == task.id);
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
                  child: const Text("Ok"),
                ),
              ],
            );
          },
        );
      },
    );

    if (result != null) {
      taskCtrlr.setTasks(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF7F6FF),
      appBar: AppBar( // for debugging only, ill be using this for a while
        title: const Text('Focus Time'), 
      ),
      body: SafeArea(
        child: sessionStarted ? buildSessionUI() : buildStartUI(),
      ),
    );
  }

  List<Widget> buildSection(String title, List<Task> tasks) {
    if (tasks.isEmpty) return [];

    return [
      Container(
        margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),

            const Spacing(height: 10),

            Column(
              children: tasks.map((task) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: buildTaskTile(task),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    ];
  }


  //  START UI
  Widget buildStartUI() {
    return Center(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [

          // I'll add an image/ animation/ icon here

          const Spacing(height: 500),

          ElevatedButton(
            onPressed: () async {
              await openTaskDialog();
              if (taskCtrlr.tasks.isNotEmpty) {
                start();
              }
            },
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
            ),
            child: const Text("START"),
          ),
        ],
      ),
    );
  }


  //  SESSION UI
  Widget buildSessionUI() {
    final pending = taskCtrlr.tasks
      .where((t) => t.status == TaskStatus.pending)
      .toList();

  final ongoing = taskCtrlr.tasks
    .where((t) => t.status == TaskStatus.ongoing)
    .toList();

    final completed = taskCtrlr.tasks
        .where((t) => t.status == TaskStatus.completed)
        .toList();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Spacing(height: 40),

        Text(
          "Session ${timerCtrlr.sessionCount + 1} of ${timerCtrlr.sessionsPerCycle}",
          style: TextStyle(
            fontSize: 16,
          ),
        ),

        const Spacing(height: 10),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(4, (i) {
            return Container(
              margin: EdgeInsets.symmetric(horizontal: 4),
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i < timerCtrlr.sessionCount ? Colors.white: Colors.grey,
              ),
            );
          }),
        ),
        
        const Spacing(height:40),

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

        const Spacing(height: 10),

        Text(
          "FOCUS SESSION",
          style: TextStyle(
            fontSize: 16,
            color: Color(0xFF6E6A8A),
          ),
        ),

        const Spacing(height: 20),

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
                timerCtrlr.isRunning ? "Pause" : "Resume",
              ),
            ),

            const Spacing(width: 10),

            ElevatedButton(
              onPressed: sessionPause,
              child: const Text("Cancel"),
            ),
          ],
        ),
        
        const Spacing(height: 20),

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

        if (sessionStarted && taskCtrlr.tasks.isNotEmpty)
          Expanded(
            child: ListView(
              children: [
                Container(
                  margin: const EdgeInsets.all(20),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    "Currently focusing on:\n${taskCtrlr.currentTask?.title ?? "No Task"}",
                  ),
                ),
                
                const Spacing(height: 12),

                if (pending.isNotEmpty) ...[
                  ...buildSection("Pending", pending),
                  const Spacing(height: 12),
                ],

                if (ongoing.isNotEmpty) ...[
                  ...buildSection("Ongoing", ongoing),
                  const Spacing(height: 12),
                ],
                
                if (completed.isNotEmpty) ...[
                  ...buildSection("Completed", completed),
                ],
              ],
            ),
          ),
      ]
    );
  }

  Widget buildTaskTile(Task task) {
    final isCurrent = task == taskCtrlr.currentTask;

    return Dismissible(
      key: ValueKey(task),
      direction: isCurrent ? DismissDirection.endToStart : DismissDirection.none,

      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.green,
          borderRadius: BorderRadius.circular(24),
        ),
        child: const Icon(Icons.check, color: Colors.white),
      ),

      confirmDismiss: (direction) async {
        final currentTask = taskCtrlr.currentTask;

        if (task != currentTask) return false;

        if (direction == DismissDirection.endToStart) {
          final confirm = await showDialog<bool>(
            context: context,
            builder: (context) {
              return AlertDialog(
                title: const Text("Complete Task"),
                content: Text("Mark \"${task.title}\" as completed?"),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text("No"),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text("Yes"),
                  ),
                ],
              );
            },
          );
        
        if (confirm == true) {
          taskCtrlr.completeTask(task);

          if (taskCtrlr.tasks.isEmpty || taskCtrlr.tasks.every((t) => t.status == TaskStatus.completed)) {
            endSessionEarly();
          }

          return true;
        }
      }

      return false;  // NOTE: This prevents the task from being removed
    },

      child: AnimatedOpacity(
        opacity: isCurrent ? 1.0 : 0.4,
        duration: const Duration(milliseconds: 200),
        child: Stack(
          children: [
            TaskCard(
              task: task,
              onTap: isCurrent ? () {} : null,
            ),

            if (!isCurrent)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.03),
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}