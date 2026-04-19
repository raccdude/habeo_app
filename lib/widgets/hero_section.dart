import 'package:flutter/material.dart';
import 'package:intl/intl.dart';


class HeroSection extends StatefulWidget {
  const HeroSection({super.key});

  @override
  State<HeroSection> createState() => _HeroSection();
}

class _HeroSection extends State<HeroSection> {
  DateTime currentDate = DateTime.now();


  @override
  Widget build(BuildContext context) {
    //String format1 = DateFormat('MM/dd/yyyy').format(currentDate);
    String format2 = DateFormat('yMMMMd').format(currentDate);
    //String format3 = DateFormat('yMd').format(currentDate);
    
    return Container(
      height: 100,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF6C63FF),
            Color(0xFF8B7FFF),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 20, 
          vertical: 20
        ),
        child: Row(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text( // test
                  format2,
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                  ),
                ),
        
                Text( // pchs
                  'Good morning! ☀️',
                  style: TextStyle(
                    fontSize: 22,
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
                child: Text( // pchs increment streak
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
      )
    );
  }
}