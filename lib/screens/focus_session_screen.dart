import 'package:flutter/material.dart';
import 'package:habeo_app/controllers/task_selection_controller.dart';
import 'package:habeo_app/controllers/timer_controller.dart';
import 'package:habeo_app/screens/break_session_screen.dart';
import 'package:habeo_app/utils/spacing.dart';
import 'package:habeo_app/utils/task_manager.dart';
import 'package:habeo_app/widgets/quote_section.dart';
import 'package:habeo_app/widgets/water_background.dart';
import 'package:habeo_app/widgets/task_card.dart';
import 'package:habeo_app/models/task.dart';

class FocusSessionScreen extends StatefulWidget {
  const FocusSessionScreen({super.key});

  @override
  State<FocusSessionScreen> createState() => _FocusSessionScreenState();
}

class _FocusSessionScreenState extends State<FocusSessionScreen> {
  final timerCtrlr = TimerController.instance;                  // Singleton timer controller
  final taskCtrlr = TaskSelectionController.instance;

  bool sessionStarted = false;

  @override
  void initState() {
    super.initState();
  }
 
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    reloadSettings();
  }

  Future<void> reloadSettings() async {
    await timerCtrlr.loadSettings();
    timerCtrlr.applyLatestSettings(); 
    if (mounted) setState(() {});       // NOTE: Rebuild UI if widget still exists
  }

  void startSession() async {
    setState(() {
      sessionStarted = true;      // NOTE: Switches UI to focus session
    });

    await timerCtrlr.loadSettings();      // NOTE: Get latest updated settings
    timerCtrlr.applyLatestSettings();     //  NOTE: Always use latest config before starting timer
    timerCtrlr.resetFocus();
    taskCtrlr.startSession();

    timerCtrlr.startTimer(() => setState(() {}), onFinish);
  }

  void onFinish() {
    timerCtrlr.pauseTimer();
    timerCtrlr.isFocus = false;
    bool longBreak = timerCtrlr.sessionCount == timerCtrlr.sessionsPerCycle - 1;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BreakSessionScreen(isLong: longBreak),     // NOTE: Navigate to break session screen
      ),
    ).then((_) {
      setState(() {
        timerCtrlr.resetFocus();
      });              
    });
  }

  void sessionPause() {
    timerCtrlr.pauseTimer();

    setState(() {
      sessionStarted = false;    // NOTE: Return to start UI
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
    bool longBreak = timerCtrlr.sessionCount == timerCtrlr.sessionsPerCycle - 1;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BreakSessionScreen(isLong: longBreak),
      ),
    ).then((_) {
        setState(() {});
      }
    );
  }


  Future<void> openTaskDialog() async {
    final theme = Theme.of(context);       // NOTE: Get the theme from main.dart
    final primary = theme.colorScheme.primary;

    final result = await showDialog<List<Task>>(
      context: context,
      builder: (context) {
        final allTasks = taskManager.tasks.where((t) => t.status != TaskStatus.completed).toList();    // NOTE: Filter tasks that are not yet completed
        List<Task> tempSelected = [];

        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text("Select Tasks"),
              content: SizedBox(
                height: 250,
                width: double.maxFinite,
                child: allTasks.isEmpty ? Center(
                  child: Text(
                    "No available tasks",
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 16,
                    ),
                  ),
                ) : ListView.builder(
                  itemCount: allTasks.length,
                  itemBuilder: (context, index) {
                    final task = allTasks[index];
                    final isCompleted = task.status == TaskStatus.completed;
                    final isSelected = tempSelected.any((t) => t.id == task.id);     // NOTE: Check if task is selected

                    return GestureDetector(
                        onTap: isCompleted ? null : () {        
                              setStateDialog(() {       //  NOTE: This shows the uncompleted selected tasks
                                if (isSelected) {
                                  tempSelected.removeWhere((t) => t.id == task.id);
                                } else {
                                  tempSelected.add(task);
                                }
                              });
                            },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          
                          //  HIHGHLIGHT SELCTED TASKS
                          border: isSelected ? Border.all(
                            color: primary,
                            width: 2,
                          ) : Border.all(
                            color: Colors.transparent,
                          ),
                          boxShadow: isSelected ? [ BoxShadow(
                            color: primary.withValues(alpha: 1.5),
                            offset: Offset(0, 3),
                            blurRadius: 10,
                          )] : [],
                        ),

                        //  GREY OUT UNSELECTED TASKSS
                        child: AnimatedOpacity(
                          opacity: isSelected ? 1.0 : 0.4,
                          duration: Duration(milliseconds: 200),
                          child: TaskCard(
                            task: task,
                            onTap: null,
                            showStatus: true,
                          ),
                        ),
                      ),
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
      taskCtrlr.setTasks(result);     // NOTE: Save selected tasks
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF7F6FF),
      appBar: AppBar( // for debugging only, ill be using this for a while
        title: const Text(
          'FOCUS',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        centerTitle: true,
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


  //  ____________________ |  START UI  | ____________________
  Widget buildStartUI() {
    return Center(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Spacing(height: 200),

          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: () async {
                await openTaskDialog();
                if (taskCtrlr.tasks.isNotEmpty) {
                  startSession();
                }
              },
              style: ElevatedButton.styleFrom(
                shape: const CircleBorder(),
                padding: const EdgeInsets.all(45),
              ),
              child: const Icon(
                Icons.play_arrow,
                size: 60,
              ),
            ),
          ),

          const Spacing(height: 200),

          QuoteSection(showContainer: false),
        ],
      ),
    );
  }


  //  ____________________ |  SESSION UI  | ____________________
  Widget buildSessionUI() { 
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final surface = theme.colorScheme.surface;
    final onSurface = theme.colorScheme.onSurface;
    
    //  NOTE: USED FOR THE WATER BG
    final progress = timerCtrlr.isFocus
      ? timerCtrlr.focusProgress
      : timerCtrlr.breakProgress;

    final ongoing = taskCtrlr.tasks
      .where((t) => t.status == TaskStatus.ongoing && t != taskCtrlr.currentTask)     //  NOTE: Exclue current task so I can use it on "currently working on" + task widget
      .toList();

    final completed = taskCtrlr.tasks
      .where((t) => t.status == TaskStatus.completed)
      .toList();
    
    final cycles = timerCtrlr.sessionsPerCycle;

    return Stack(
      children: [
        Positioned.fill(
          child: WaterBackground(
            progress: progress,
            color: primary,
            mode: WaterMode.fill,
          ),
        ),

        Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Spacing(height: 40),

            Text(
              "Session ${timerCtrlr.sessionCount + 1} of $cycles",
              style: TextStyle(
                fontSize: 16,
                color: onSurface,
              ),
            ),

            const Spacing(height: 10),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(cycles, (i) {
                return Container(
                  margin: EdgeInsets.symmetric(horizontal: 4),
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < timerCtrlr.sessionCount ? primary: onSurface.withValues(alpha: 0.3),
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
                color: surface,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                timerCtrlr.formatTimer(),
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: onSurface,
                ),
              ),
            ),

            const Spacing(height: 30),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      if (timerCtrlr.isRunning) {
                        timerCtrlr.pauseTimer();
                      } else {
                        timerCtrlr.startTimer(() => setState(() {}), onFinish);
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
                        color: surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: onSurface.withValues(alpha: 0.2)),
                      ),
                      child: Text(
                        taskCtrlr.tasks.isEmpty ? "Choose Task/s" : taskCtrlr.tasks.map((t) => t.title).join(", "),
                        style: TextStyle(color: onSurface),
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
                        color: surface,
                        border: Border.all(
                          color: primary, 
                          width: 2),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: primary.withValues(alpha: 0.15),    //  NOTE: FOR SOFT GLOW ON THE CURRENT TASK
                            blurRadius: 12,
                            offset: Offset(0, 4),
                          ),
                        ]
                      ),
                      
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "CURRENT TASK",
                            style: TextStyle(
                              color: primary,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 10),

                          if (taskCtrlr.currentTask != null)
                            buildTaskTile(taskCtrlr.currentTask!)
                          else
                            Text(
                              "No Task",
                              style: TextStyle(
                                color: onSurface.withValues(alpha: 0.6),
                              ),
                            ),
                        ],
                      ),
                    ),
                    
                    const Spacing(height: 12),

                    if (ongoing.isNotEmpty) ...[
                      ...buildSection("ONGOING", ongoing),
                      const Spacing(height: 12),
                    ],
                    
                    if (completed.isNotEmpty) ...[
                      ...buildSection("COMPLETED", completed),
                    ],
                  ],
                ),
              ),
          ]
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
          setState(() {});
          
          if (taskCtrlr.tasks.isEmpty || taskCtrlr.tasks.every((t) => t.status == TaskStatus.completed)) {
            endSessionEarly();
          }

          return true;
        }
      }

      return false;     //  NOTE: This prevents the task from being removed
    },

      child: AnimatedOpacity(
        opacity: isCurrent ? 1.0 : 0.4,
        duration: const Duration(milliseconds: 200),
        child: Stack(
          children: [
            TaskCard(
              task: task,
              onTap: isCurrent ? () {} : null,
              showStatus: false,   /// TEMPO - MIGHT REMOVE LATER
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