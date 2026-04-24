import 'package:flutter/material.dart';
import 'package:habeo_app/screens/focus_session_screen.dart';

class StartFocusSession extends StatelessWidget {
  const StartFocusSession({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap:() {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => FocusSessionScreen(),)
          );
        },
        borderRadius: BorderRadius.circular(24),
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 20),
          //height: 80,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF6C63FF),
                Color(0xFF4ECDC4),
              ],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(     
                      'Start Focus Session',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text( // plsch by default
                      '25 min • Pomodoro',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              
              Spacer(),
      
              Icon(
                Icons.play_arrow,
                color: Colors.white,
                size: 30,
              ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}