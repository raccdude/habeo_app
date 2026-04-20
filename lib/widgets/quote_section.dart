//import 'dart:math'; // rand

import 'package:flutter/material.dart';

class QuoteSection extends StatelessWidget {
  const QuoteSection({super.key});

  @override
  Widget build(BuildContext context) {
    final List<String> quotes = [
      "Discipline builds the life motivation can’t.",
      "Consistency beats intensity.",
      "Start before you're ready.",
      "Make today count.",
      "You become what you repeat.",
      "Stay consistent. Small steps matter.",
      "Do it tired. Do it unmotivated. Just do it.",
      "Consistency beats intensity.",
      "Small steps daily. Big results eventually.",
      "Focus on progress, not perfection.",
      "Your future is built in your daily habits.",
      "What you do today compounds tomorrow.",
      "Action creates clarity.",
      "You don’t need more time.\nYou need more focus.",
      "Hard days build strong minds.",
      "Excuses delay the life you want.",
      "Comfort is the enemy of growth.",
      "Show up, even when it’s hard.",
      "You become what you repeat.",
      "One task at a time. Finish it.",
      "Don’t wait for motivation. Create it.",
      "Growth feels uncomfortable for a reason.",
      "Make today count.",
    ];

    final int index = DateTime.now().day % quotes.length;

    final String todayQuote = quotes[index];

    //final String nowQuote = quotes[Random().nextInt(quotes.length)]; random gen

    /* IMPLEMENT FUTURE - category based 
    String getTodayQuote() {
      final hour = DateTime.now().hour;

      return switch (hour) {
        < 12 => 'quotes',

        _ => '',
      };
    }
    */

    return Container(
      height: 75,
      width: 330,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFFEAE9FF),
          width: 1.5,
        ),

      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 20, 
          vertical: 10,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text('"$todayQuote"',
              style: TextStyle(
                fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}