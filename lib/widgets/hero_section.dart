import 'package:flutter/material.dart';
import 'package:habeo_app/services/streak_service.dart';
import 'package:intl/intl.dart';

class HeroSection extends StatefulWidget {
  const HeroSection({super.key});

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection> {
  final DateTime currentDate = DateTime.now();

  String getGreetingMessage(DateTime currentDate) {
    final hour = currentDate.hour;
    return switch (hour) {
      < 12 => 'Good morning! ☀️',
      < 18 => 'Good afternoon! 🌤️',
      < 21 => 'Good evening! 🌙',
      _ => 'Late session?',
    };
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormat('MM/dd/yyyy • EEEE').format(currentDate);
    final streak = StreakService.instance.streakCount;

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF6C63FF), Color(0xFF8B7FFF)],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        child: Row(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  formattedDate,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFFdddaff),
                  ),
                ),
                Text(
                  getGreetingMessage(currentDate),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),

            const Spacer(),

            Container(
              height: 30,
              width: 110,
              decoration: BoxDecoration(
                color: const Color(0xFF9990ff),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  '🔥 $streak day${streak == 1 ? '' : 's'}',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
