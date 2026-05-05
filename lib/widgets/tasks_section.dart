import 'package:flutter/material.dart';
import 'package:habeo_app/models/task.dart';
import 'package:habeo_app/utils/spacing.dart';
import 'package:habeo_app/utils/task_manager.dart';
import 'package:habeo_app/widgets/task_card.dart';
import 'package:hive_flutter/hive_flutter.dart';

class TasksSection extends StatefulWidget {
  final Function(Task) onTaskTap;
  final VoidCallback onUpdate;
  const TasksSection({super.key, required this.onTaskTap, required this.onUpdate,});

  @override
  State<TasksSection> createState() => _TasksSectionState();
}

class _TasksSectionState extends State<TasksSection> {
  String selectedStatus = 'All';

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
    valueListenable: Hive.box<Task>('tasksBox').listenable(),
    builder: (context, Box<Task> box, _) {

      final allTasks = box.values.toList();

      final filteredTasks = selectedStatus == 'All'
          ? allTasks
          : allTasks.where((task) {
              return formatEnum(task.status) == selectedStatus;
            }).toList();
    
    debugPrint('Tasks: ${taskManager.tasks.length}');
    debugPrint('Trash: ${taskManager.trash.length}');

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Tasks',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF1E1B4B),
                ),
              ),
      
              Spacer(), 
              
              IconButton( 
                icon: const Icon(Icons.sort),
                color: Theme.of(context).colorScheme.primary,
                onPressed:() {
                  // func sort logic  
                },
      
              ),
            ],
          ),

          // ALL TASKS ──────────────────────────────────────────────────────────────
          
          Row(
            children: [
              SizedBox(
                height: 30,
                width: 40,
                child: TextButton(
                  onPressed:() {
                    setState(() => selectedStatus = 'All');
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: const Color(0xFFEAE9FF),
                    padding: EdgeInsets.all(5),
                  ),
                  child: const Text(
                    'All',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    )
                    
                  )
                ),
              ),

              Spacing(width: 10),

              // ONGOING ──────────────────────────────────────────────────────────────

              Expanded(
                child: SizedBox(
                  height: 30,
                  width: 80,
                  child: TextButton( 
                    onPressed:() {
                      setState(() => selectedStatus = 'Ongoing');
                    },
                    style: TextButton.styleFrom(
                      backgroundColor: Color(0xFFEAE9FF),
                      padding: EdgeInsets.all(5),
                    ),
                    child: const Text(
                      'Ongoing',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              ),
          
              Spacing(width: 10),

              // PENDING TASKS ──────────────────────────────────────────────────────────────

              Expanded(
                child: SizedBox(
                  height: 30,
                  width: 80,
                  child: TextButton( 
                    onPressed:() {
                      setState(() => selectedStatus = 'Pending');
                    },
                    style: TextButton.styleFrom(
                      backgroundColor: Color(0xFFEAE9FF),
                      padding: EdgeInsets.all(5),
                    ),
                    child: Center(
                      child: const Text(
                        'Pending',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          ),
                      ),
                    ),
                  ),
                ),
              ),
          
              Spacing(width: 12),

              // COMPLETED TASKS ──────────────────────────────────────────────────────────────

              Expanded(
                child: SizedBox(
                  height: 30,
                  width: 100,
                  child: TextButton( 
                    onPressed:() {
                      setState(() => selectedStatus = 'Completed');
                    },
                    style: TextButton.styleFrom(
                      backgroundColor: Color(0xFFEAE9FF),
                      padding: EdgeInsets.all(5),
                    ),
                    child: const Text(
                      'Completed',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
      
          Spacing(height: 12),  

          // TASK CARD DISPLAY ──────────────────────────────────────────────────────────────
          
          if (filteredTasks.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  'No tasks yet',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            )
          else
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filteredTasks.length,

              onReorder: (oldIndex, newIndex) {
                setState(() {
                  if (newIndex > oldIndex) newIndex--;

                  final task = taskManager.tasks.removeAt(oldIndex);
                  taskManager.tasks.insert(newIndex, task);
                });
              },

              itemBuilder: (context, index) {
                final task = filteredTasks[index];
                
              return Dismissible(
                key: ValueKey(task.id),
                direction: DismissDirection.horizontal,
                confirmDismiss: (direction) async {
                  if (direction == DismissDirection.endToStart) {
                    await taskManager.markTaskCompleted(task);
                    widget.onUpdate();               
                    return false; 
                  }
                  return true; 
                },

                onDismissed: (direction) async {
                  if (direction == DismissDirection.startToEnd) {  
                    await taskManager.moveToTrash(task);    
                    widget.onUpdate();
                  }
                },

                background: Container(
                  alignment: Alignment.centerLeft,
                  padding: EdgeInsets.only(left: 20),
                  decoration: BoxDecoration(
                    color: Color(0xFFFFE5E5),
                    borderRadius: BorderRadius.circular(24), 
                  ),
                  child: Icon(
                    Icons.delete, 
                    color: Colors.red,
                  ),
                ),

                secondaryBackground: Container(
                  alignment: Alignment.centerRight,
                  padding: EdgeInsets.only(right: 20),
                  decoration: BoxDecoration(
                    color: Color(0xFFE8F5E9),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Icon(
                    Icons.check,
                    color: Colors.green,
                    size: 30,
                  )
                ),
                
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: TaskCard(
                    task: task,
                    onTap: () => widget.onTaskTap(task), // ref wid since state, conv to stlf
                  ),
                ),
              );
            }),
          ],
        ),
      );
    });
  }
}
