import 'package:flutter/material.dart';
import 'package:habeo_app/models/task.dart';
import 'package:habeo_app/models/timer_model.dart';
import 'package:habeo_app/screens/home_screen.dart';
import 'package:hive_flutter/hive_flutter.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Hive.initFlutter();
  Hive.registerAdapter(TaskAdapter());
  Hive.registerAdapter(PriorityLabelAdapter());   // these two were added since we are using enum for prioritty and task status and Hive cannot store enum
  Hive.registerAdapter(TaskStatusAdapter());
  Hive.registerAdapter(TimerModelAdapter());

  await Hive.openBox<Task>('tasksBox');
  await Hive.openBox<Task>('trashBox');
  await Hive.openBox<TimerModel>('timerBox');

  // tempo debug remove after testing
  //await tasksBox.clear();
  //await trashBox.clear();
  
  runApp(const HabeoApp());
}

class HabeoApp extends StatelessWidget {
  const HabeoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF6C63FF), // SOFT INDIGO
          onPrimary: Color(0xFFEAE9FF), // INSIDE UI
          
          secondary: Color(0xFF4ECDC4), // ACCENT
          onSecondary: Color(0xFFFFCBB5), // INSIDE UI
          
          // COLORS
          //  0xFFFFCBB5 - NEUTRAL ORANGE
          //  0xFFEAE9FF - NEUTRAL INDIGO
          //  0xFF9990ff - LIGHT INDIGO
          //  0xFFFF8C69 - CONTRAST ORANGE
          //  0xFFF7F6FF - SCAFFOLD 
          //  0xFF1E1B4B - DARK BLUE TEXT
          //  0xFFFF6B6B - HIGH PRIORITY
          //  0xFFFFB347 - MEDIUM PRIORITY
          //  0xFF52C97A - LOW PRIORITY

          surface: Colors.white, // BG WIDGETS ( APP BAR, CONTAINERS )
          onSurface: Color(0xFF6E6A8A), // TEXTS, ICONS
        ),
      ),
      
      home: const HomeScreen(),  
    );
  }
}

