import 'package:flutter/material.dart';
import 'package:habeo_app/controllers/timer_controller.dart';
import 'package:habeo_app/screens/dashboard_screen.dart';
import 'package:habeo_app/screens/focus_session_screen.dart';
import 'package:habeo_app/screens/settings_screen.dart';
import 'package:habeo_app/screens/task_history_screen.dart';
import 'package:habeo_app/screens/notifications_screen.dart'; // Import this
import 'package:habeo_app/widgets/notification_popups.dart'; // Import our popup
import 'package:habeo_app/models/notification_model.dart'; // Import the mock data

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  // Added NotificationsScreen back to the list
  final List<Widget> _screens = [
    const DashboardScreen(),
    const TaskHistoryScreen(),
    const FocusSessionScreen(),
    const NotificationsScreen(), // Index 3
    const SettingsScreen(), // Index 4
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],

      // Temporary Floating Action Button to test the popup
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton(
              backgroundColor: const Color(0xFF6C63FF),
              onPressed: () {
                // Trigger the top popup for testing
                showTopNotification(context, mockNotifs[0]);
              },
              child: const Icon(Icons.notification_add, color: Colors.white),
            )
          : null,

      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        selectedItemColor: const Color(0xFF6C63FF),
        unselectedItemColor: const Color(0xFF6E6A8A),
        onTap: (index) async {
          setState(() {
            _selectedIndex = index;
          });

          // Logic adjustment: Settings is now index 4 because of Notifications
          if (index == 4) {
            await TimerController.instance.loadSettings();
            TimerController.instance.applyLatestSettings();
            setState(() {});
          }
        },

        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.task), label: 'Tasks'),
          BottomNavigationBarItem(icon: Icon(Icons.timer), label: 'Session'),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: 'Inbox',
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
        ],
      ),
    );
  }
}
