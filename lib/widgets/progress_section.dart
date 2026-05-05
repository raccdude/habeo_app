import 'package:flutter/material.dart';
import 'package:habeo_app/models/task.dart';
import 'package:habeo_app/utils/spacing.dart';
import 'package:habeo_app/utils/task_manager.dart';

class ProgressSection extends StatefulWidget {
  const ProgressSection({super.key});

  @override
  State<ProgressSection> createState() => _ProgressSection();
}

class _ProgressSection extends State<ProgressSection> {
  double getProgress(int completed, int total) {
    if (total == 0) return 0;

    return completed / total;
  }

  @override
  Widget build(BuildContext context) {
    final completed = taskManager.tasks.where((task) => task.status == TaskStatus.completed).length; 
    final total = taskManager.tasks.length;
    final progress = getProgress(completed, total);
  
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20),
      height: 110,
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
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Daily progress',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                Spacer(),
                
                Text( // interpolation
                  '$completed/$total tasks',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),

            Spacing(height: 5),

            LinearProgressIndicator(
              value: progress,
              minHeight: 12,
              borderRadius: BorderRadius.circular(12),
            ),

            Spacing(height: 5),

            Text(
              '${(progress * 100).toInt()}% complete • Keep going!',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      )
    );
  }
}