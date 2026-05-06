import 'package:flutter/material.dart';
import 'package:habeo_app/models/task.dart';
import 'package:habeo_app/models/timer_model.dart';
import 'package:habeo_app/screens/home_screen.dart';
import 'package:habeo_app/services/notification_service.dart';
import 'package:habeo_app/services/streak_service.dart';
import 'package:habeo_app/utils/task_manager.dart';
import 'package:hive_flutter/hive_flutter.dart';

// GLOBAL KEY — allows popups from TimerController and NotificationService
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  // Hive Adapter Registration
  Hive.registerAdapter(TaskAdapter());
  Hive.registerAdapter(PriorityLabelAdapter());
  Hive.registerAdapter(TaskStatusAdapter());
  Hive.registerAdapter(TimerModelAdapter());

  // Hive Boxes
  await Hive.openBox<Task>('tasksBox');
  await Hive.openBox<Task>('trashBox');
  await Hive.openBox<TimerModel>('timerBox');
  await StreakService.init(); // REQ-41–51 streak persistence

  // ── Streak check on app launch (REQ-44, REQ-49) ───────────────────────────
  await StreakService.instance.checkAndResetIfMissed();
  StreakService.instance.checkStreakWarning();

  // ── Start global deadline polling (REQ-48) ────────────────────────────────
  NotificationService.instance.startDeadlinePolling([
    () => taskManager.checkDeadlines(),
  ]);

  runApp(const HabeoApp());
}

class HabeoApp extends StatelessWidget {
  const HabeoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // CRITICAL: NavigatorKey enables global notification toasts
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF6C63FF),
          onPrimary: Color(0xFFEAE9FF),
          secondary: Color(0xFF4ECDC4),
          onSecondary: Color(0xFFFFCBB5),
          surface: Colors.white,
          onSurface: Color(0xFF6E6A8A),
        ),
      ),

      home: const HomeScreen(),
    );
  }
}
