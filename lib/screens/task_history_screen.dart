import 'package:flutter/material.dart';
import 'package:habeo_app/models/task.dart';
import 'package:habeo_app/screens/home_screen.dart';
import 'package:habeo_app/utils/spacing.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';

class TaskHistoryScreen extends StatefulWidget {
  const TaskHistoryScreen({super.key});

  @override
  State<TaskHistoryScreen> createState() => _TaskHistoryScreenState();
}

class _TaskHistoryScreenState extends State<TaskHistoryScreen> {
  String selectedStatus = 'All';
  String searchQuery = ''; 

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: Hive.box<Task>('tasksBox').listenable(),
    builder: (context, Box<Task> box, _) {

    final allTasks = box.values.toList();

        // SEARCH
    final searchedTasks = allTasks.where((task) {
      return task.title.toLowerCase().contains(searchQuery.toLowerCase());
    }).toList();

    // FILTER STATUS
    final filteredTasks = selectedStatus == 'All'
        ? searchedTasks
        : searchedTasks.where((task) {
            return formatEnum(task.status) == selectedStatus;
          }).toList();

    
  

    return Scaffold(
      backgroundColor: Color(0xFFF7F6FF),
      appBar: AppBar(
        title: Text(
          'Search tasks',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),

        actions: [
          TextButton(
            onPressed:() {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => HomeScreen()),
              );
            },

            child: const Text(
              'Cancel'
            ),
          ),

        ]
      ),

      body: Container(
        margin: EdgeInsets.symmetric(horizontal: 18),
        child: Column(
          children: [
        
            // TEXT FIELD ────────────────────────────────────────────────────────────── 
          
            TextField(
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
        
              decoration: InputDecoration(
                hintText: 'Search tasks...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            Spacing(height: 12),
        
            // FILTER BY STATUS ────────────────────────────────────────────────────────────── 
          
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Filter by\nStatus',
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
                          backgroundColor: selectedStatus == 'All'
                              ? Theme.of(context).colorScheme.primary
                              : Color(0xFFEAE9FF),
                          padding: EdgeInsets.all(5),
                        ),
        
                        child: Text(
                          'All',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: selectedStatus == 'All'
                                ? FontWeight.bold
                                : FontWeight.w400,
                            color: selectedStatus == 'All'
                                ? Colors.white
                                : Theme.of(context).colorScheme.primary,
                          ),
                          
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
                            backgroundColor: selectedStatus == 'Ongoing'
                              ? Theme.of(context).colorScheme.primary
                              : Color(0xFFEAE9FF),
                            padding: EdgeInsets.all(5),
                          ),
        
                          child: Text(
                            'Ongoing',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: selectedStatus == 'Ongoing'
                                ? FontWeight.bold
                                : FontWeight.w400,
                              color: selectedStatus == 'Ongoing'
                                ? Colors.white
                                : Theme.of(context).colorScheme.primary,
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
                            backgroundColor: selectedStatus == 'Pending'
                              ? Theme.of(context).colorScheme.primary
                              : Color(0xFFEAE9FF),
                            padding: EdgeInsets.all(5),
                          ),
        
                          child: Center(
                            child: Text(
                              'Pending',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: selectedStatus == 'Pending'
                                ? FontWeight.bold
                                : FontWeight.w400,
                              color: selectedStatus == 'Pending'
                                ? Colors.white
                                : Theme.of(context).colorScheme.primary,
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
                            backgroundColor: selectedStatus == 'Completed'
                              ? Theme.of(context).colorScheme.primary
                              : Color(0xFFEAE9FF),
                            padding: EdgeInsets.all(5),
                          ),
                          
                          child: Text(
                            'Completed',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: selectedStatus == 'Completed'
                                ? FontWeight.bold
                                : FontWeight.w400,
                              color: selectedStatus == 'Completed'
                                ? Colors.white
                                : Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          
          
          ]
        ),
      )
    );
    }
    );
  }
}