import 'package:flutter/material.dart';
import 'package:habeo_app/models/task.dart';
import 'package:habeo_app/utils/spacing.dart';
import 'package:habeo_app/utils/task_manager.dart';
import 'package:habeo_app/widgets/task_card.dart';

class TasksSection extends StatefulWidget {
  final Function(Task) onTaskTap;
  final String selectedStatus;
  const TasksSection({super.key, required this.onTaskTap, this.selectedStatus});

  @override
  State<TasksSection> createState() => _TasksSectionState();
}

class _TasksSectionState extends State<TasksSection> {
  final filteredTasks = taskManager.tasks.where((task) {
    return task.status == selectedStatus;
  },);

  @override
  Widget build(BuildContext context) {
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
              
              IconButton( // adjust edge
                icon: const Icon(Icons.sort),
                color: Theme.of(context).colorScheme.primary,
                onPressed:() {
                  // func sort logicc
                },
      
              ),
            ],
          ),
      
          Row(
            children: [
              SizedBox(
                height: 30,
                width: 95,
                child: TextButton( // ONGOING
                  onPressed:() {
                    setState(() {
                      final ongoingTasks = taskManager.tasks.where((task) => task.status == 'Ongoing');

                    });
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: Color(0xFFEAE9FF),
                    padding: EdgeInsets.symmetric(
                      horizontal: 20, 
                    ),
                  ),
                  child: Text(
                    'Ongoing',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ),
          
              Spacing(width: 10),
          
              SizedBox(
                height: 30,
                width: 85,
                child: TextButton( // PENDING
                  onPressed:() {
                    // func
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: Color(0xFFEAE9FF),
                    padding: EdgeInsets.symmetric(
                      horizontal: 14,
                    ),
                  ),
                  child: Text(
                    'Pending',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      ),
                  ),
                ),
              ),
          
              Spacing(width: 10),
          
              SizedBox(
                height: 30,
                width: 100,
                child: TextButton( // COMPLETED
                  onPressed:() {
                    // func
                  },
                  style: TextButton.styleFrom(
                    backgroundColor: Color(0xFFEAE9FF),
                    padding: EdgeInsets.symmetric(
                      horizontal: 14,
                    ),
                  ),
                  child: Text(
                    'Completed',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ],
          ),
      
          Spacing(height: 12),  
          
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: taskManager.tasks.length,
            itemBuilder: (context, index) {
              final task = taskManager.tasks[index];
      
              return Dismissible(
                key: ValueKey(task),
                direction: DismissDirection.horizontal,
                onDismissed: (direction) {
                  if (direction == DismissDirection.startToEnd) {       
                    taskManager.removeTask(task);
                    taskManager.addToTrash(task);
                  } else {
                    taskManager.markTaskCompleted(task);  // NOTE: REMOVE THIS FROM PRINT, USED TO TEMPORARILY REMOVE THE ERROR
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

                child: TaskCard(
                  task: task,
                  onTap: () => widget.onTaskTap(task), // ref wid since state, conv to stlf
                ),
              );
            }, 

            separatorBuilder:(context, index) {
              return Spacing(height: 10);
            },
          ),
        ],
      ),
    );
  }
}