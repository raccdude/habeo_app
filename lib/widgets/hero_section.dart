import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class HeroSection extends StatefulWidget {
  const HeroSection({super.key});

  @override
  State<HeroSection> createState() => _HeroSection();
}

class _HeroSection extends State<HeroSection> {
  final DateTime currentDate = DateTime.now();

  String getGreetingMessage(DateTime currentDate) {
    final hour = currentDate.hour; // 24 hr format

    return switch (hour) {
      < 12 => 'Good morning! ☀️',
      < 18 => 'Good afternoon! 🌤️',
      < 21 => 'Good evening! 🌙',
      < 12 => 'Wrapping up today? ', // night
      _ => 'Late session? Keep it light', // late night
    };
  }

  @override
  Widget build(BuildContext context) {
    String formattedDate = DateFormat('MM/dd/yyyy • EEEE').format(currentDate);

    return Container(
      //height: 100,
      width: double.infinity,
      decoration: BoxDecoration(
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
                  style: TextStyle(
                    fontSize: 16, // or 14
                    fontWeight: FontWeight.w500,
                    color: Color(0xFFdddaff),
                  ),
                ),

                Text(
                  getGreetingMessage(currentDate),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),

            Spacer(),

            Container(
              height: 30,
              width: 100,
              decoration: BoxDecoration(
                color: Color(0xFF9990ff),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  // pchs increment streak
                  '🔥 12 days',
                  style: TextStyle(
                    fontSize: 16,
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
