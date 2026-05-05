import 'package:flutter/material.dart';
import 'package:habeo_app/models/task.dart';
import 'package:habeo_app/models/timer_model.dart';
import 'package:habeo_app/screens/home_screen.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:habeo_app/screens/notifications_screen.dart';
import 'package:habeo_app/widgets/notification_popups.dart'; // UNSUSED
import 'package:habeo_app/models/notification_model.dart'; // UNSUSED


// GLOBAL KEY FOR DYNAMIC POPUPS
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  // Hive Adapters Registration
  Hive.registerAdapter(TaskAdapter());
  Hive.registerAdapter(PriorityLabelAdapter());   // these two were added since we are using enum for prioritty and task status and Hive cannot store enum
  Hive.registerAdapter(TaskStatusAdapter());
  Hive.registerAdapter(TimerModelAdapter());

  // Hive Boxes - Dito nakatago ang task list mo para sa "Task Box" functionality
  await Hive.openBox<Task>('tasksBox');
  await Hive.openBox<Task>('trashBox');
  await Hive.openBox<TimerModel>('timerBox');

  // tempo debug remove after testing
  //await tasksBox.clear();
  //await trashBox.clear();
  
  runApp(const HabeoApp()
    );                            
}

class HabeoApp extends StatelessWidget {
  const HabeoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // CRITICAL: NavigatorKey allows popups from the TimerController
      navigatorKey: navigatorKey,

      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF6C63FF), // SOFT INDIGO
          onPrimary: Color(0xFFEAE9FF), // INSIDE UI
          secondary: Color(0xFF4ECDC4), // ACCENT
          onSecondary: Color(0xFFFFCBB5), // INSIDE UI
          surface: Colors.white, // BG WIDGETS
          onSurface: Color(0xFF6E6A8A), // TEXTS, ICONS
        ),
      ),

      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/notifications': (context) => const NotificationsScreen(),
      },
    );
  }
}
