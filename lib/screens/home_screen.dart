import 'dart:async';
import 'package:flutter/material.dart';
import 'package:habeo_app/controllers/timer_controller.dart';
import 'package:habeo_app/screens/dashboard_screen.dart';
import 'package:habeo_app/screens/focus_session_screen.dart';
import 'package:habeo_app/screens/settings_screen.dart';
import 'package:habeo_app/screens/task_history_screen.dart';
import 'package:habeo_app/screens/notifications_screen.dart';
import 'package:habeo_app/services/notification_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  int _unreadCount = 0;
  StreamSubscription? _notifSub;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const TaskHistoryScreen(),
    const FocusSessionScreen(),
    const NotificationsScreen(),
    const SettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();

    // Live badge count — rebuilds the nav bar dot whenever a notification arrives
    _notifSub = NotificationService.instance.notificationsStream.listen((_) {
      if (mounted) {
        setState(() {
          _unreadCount = NotificationService.instance.unreadCount;
        });
      }
    });

    // Seed initial count
    _unreadCount = NotificationService.instance.unreadCount;
  }

  @override
  void dispose() {
    _notifSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        selectedItemColor: const Color(0xFF6C63FF),
        unselectedItemColor: const Color(0xFF6E6A8A),
        onTap: (index) async {
          setState(() {
            _selectedIndex = index;
          });

          if (index == 3) {
            // Inbox — clear badge after a short delay (screen marks all read)
            Future.delayed(const Duration(milliseconds: 400), () {
              if (mounted) setState(() => _unreadCount = 0);
            });
          }

          if (index == 4) {
            await TimerController.instance.loadSettings();
            TimerController.instance.applyLatestSettings();
            setState(() {});
          }
        },
        items: [
          const BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          const BottomNavigationBarItem(icon: Icon(Icons.task), label: 'Tasks'),
          const BottomNavigationBarItem(
            icon: Icon(Icons.timer),
            label: 'Session',
          ),

          // ── Inbox tab with live unread badge ──────────────────────────────
          BottomNavigationBarItem(
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.notifications_outlined),
                if (_unreadCount > 0)
                  Positioned(
                    right: -4,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      decoration: const BoxDecoration(
                        color: Color(0xFFFF6B6B),
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        _unreadCount > 99 ? '99+' : '$_unreadCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
            label: 'Inbox',
          ),

          const BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
