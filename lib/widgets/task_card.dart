import 'package:flutter/material.dart';
import 'package:habeo_app/models/task.dart';
import 'package:habeo_app/utils/spacing.dart';
import 'package:intl/intl.dart';

class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback? onTap;
  final bool showStatus;        /// TEMPORARY - MIGHT REMOVE

  const TaskCard({super.key, required this.task, required this.onTap, this.showStatus = true});    /// TEMPORARY - MIGHT REMOVE: this.showStatus = true
  
  Color getPriorityColor(PriorityLabel priority) { // switch expre
    return switch (priority) {
       PriorityLabel.high => const Color(0xFFFF6B6B),
       PriorityLabel.medium =>  const Color(0xFFFFB347),
       PriorityLabel.low => const Color(0xFF52C97A), 
    };
  }

  Color getStatusColor(TaskStatus status) { // update later 
    return switch (status) { // switch state
      TaskStatus.pending => const Color(0xFFFDF5E8),
      TaskStatus.ongoing => const Color(0xFFEAE9FF),
      TaskStatus.completed => Color(0xFFEAE9FF),
    };
  }

  Color getTextColor(TaskStatus status) { // update later
    return switch (status) {
      TaskStatus.pending => const Color(0xFFC7932B),
      TaskStatus.ongoing => const Color(0xFF6C63FF), 
      TaskStatus.completed => Color(0xFF6C63FF),
    };
  }

  @override
  Widget build(BuildContext context) {
    final priorityColor = getPriorityColor(task.priority);
    final formattedDate = task.dueDate == null
        ? 'N/A'
        : DateFormat('MMM dd').format(task.dueDate!);
    
    final statusColor = getStatusColor(task.status);
    final textColor = getTextColor(task.status);
    
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.all(Radius.circular(24)),      //  I've changed this to remove the rough edge
        child: Container(
          height: 80,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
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
                Icon(
                  Icons.circle,
                  color: priorityColor, // plsch by priority
                  size: 12,
                ),
            
                Spacing(width: 12 ),
                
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
                      ),
                    ),
                  ],
                ),
              
                Spacer(),
                
                if (showStatus)   /// TEMPORARY - MIGHT REMOVE: IF STATEMENT (DO NOT REMOVE THE BLOCK OF CODE INSIDE)
                  Container(
                    height: 22, 
                    width: 65,  
                    decoration: BoxDecoration(
                      color: statusColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  
                    child: Center(
                      child: Text( // plch ongo / pend
                        formatEnum(task.status),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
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