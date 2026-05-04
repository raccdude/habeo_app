import 'package:flutter/material.dart';
import 'package:habeo_app/models/notification_model.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F6FF), // Your Scaffold BG
      appBar: AppBar(
        title: const Text(
          "Notifications",
          style: TextStyle(color: Color(0xFF1E1B4B)),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF1E1B4B)),
      ),
      body: ListView.builder(
        itemCount: mockNotifs.length,
        itemBuilder: (context, index) {
          final n = mockNotifs[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: const Color(0xFFEAE9FF),
                child: Icon(
                  Icons.notifications,
                  color: const Color(0xFF6C63FF),
                ),
              ),
              title: Text(n.title),
              subtitle: Text(n.message),
            ),
          );
        },
      ),
    );
  }
}
