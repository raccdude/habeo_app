import 'package:flutter/material.dart';
import 'package:habeo_app/models/task.dart';
import 'package:habeo_app/utils/spacing.dart';
import 'package:intl/intl.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback? onTap;
  final bool showStatus;        /// TEMPORARY - MIGHT REMOVE

  const TaskCard({super.key, required this.task, required this.onTap, this.showStatus = true});    /// TEMPORARY - MIGHT REMOVE: this.showStatus = true
  
  Color getPriorityColor(PriorityLabel priority) { 
    return switch (priority) {
       PriorityLabel.high => const Color(0xFFFF6B6B),
       PriorityLabel.medium =>  const Color(0xFFFFB347),
       PriorityLabel.low => const Color(0xFF52C97A), 
    };
  }

  Color getStatusColor(TaskStatus status) { 
    return switch (status) {
      TaskStatus.ongoing => const Color(0xFFEAE9FF),
      TaskStatus.pending => const Color(0xFFfdf5e8),
      TaskStatus.completed => const Color(0xFFeafaf0),
    };
  }

  Color getTextColor(TaskStatus status) { 
    return switch (status) {
      TaskStatus.ongoing => const Color(0xFF6C63FF),
      TaskStatus.pending => const Color(0xFFd6a65f),
      TaskStatus.completed => const Color(0xFF52c97a),
    };
  }

  @override
  Widget build(BuildContext context) {
    final priorityColor = getPriorityColor(task.priority);
    final formattedDate = task.dueDate == null
        ? 'No deadline'
        : DateFormat('MMM dd').format(task.dueDate!);
    
    final statusColor = getStatusColor(task.status);
    final textColor = getTextColor(task.status);
    
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.all(Radius.circular(24)),  
        child: Container(
          height: 80,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Color(0xFFEAE9FF),
              width: 1.5,
            ),
        
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 18,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [

                // PRIORITY ICON ────────────────────────────────────────────────────────────── 
                Icon(
                  Icons.circle,
                  color: priorityColor, 
                  size: 12,
                ),
            
                Spacing(width: 12 ),
                
                // TITLE AND DUE DATE ──────────────────────────────────────────────────────────────
                
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title, // access title
                      style: TextStyle(
                        fontSize: 16,
                        color: Color(0xFF1E1B4B),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text( 
                      'Due $formattedDate • ${formatEnum(task.priority)}', // interpolation
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: Color(0xFF84809b),
                      ),
                    ),
                  ],
                ),
              
                Spacer(),
                
                // STATUS ──────────────────────────────────────────────────────────────
                //if (showStatus)   /// TEMPORARY - MIGHT REMOVE: IF STATEMENT (DO NOT REMOVE THE BLOCK OF CODE INSIDE)
                
                Container(
                  height: 22, 
                  width: 75,  
                  decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                
                  child: Center(
                    child: Text(
                      formatEnum(task.status),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}