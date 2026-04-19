import 'package:flutter/material.dart';
import 'package:habeo_app/screens/home_screen.dart';

void main() {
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


