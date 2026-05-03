import 'package:flutter/material.dart';
import 'package:habeo_app/controllers/timer_controller.dart';
import 'package:habeo_app/screens/dashboard_screen.dart';
import 'package:habeo_app/screens/focus_session_screen.dart';
import 'package:habeo_app/screens/settings_screen.dart';
import 'package:habeo_app/screens/task_history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    DashboardScreen(),
    TaskHistoryScreen(),
    FocusSessionScreen(),
    //NotificationsScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],

      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,

        onTap:(index) async {
          setState(() {
            _selectedIndex = index;            
          });

          if (index == 3) {
            await TimerController.instance.loadSettings();     //  NOTE: Apply and updates remainingSeconds and ensures timer uses new durations
            TimerController.instance.applyLatestSettings();
            setState(() {});
          }
        },

        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.task),
            label: 'Tasks',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.timer),
            label: 'Session',
          ),
          
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ]
      ),
    );
  }
}