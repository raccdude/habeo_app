import 'package:flutter/material.dart';

class ResumeSession extends StatelessWidget {
  const ResumeSession({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20),
      height: 80,
      width: 330,
      decoration: BoxDecoration(
        color: Color(0xFFfff0eb),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Color(0xFFFFCBB5),
          width: 1.5,
        ),
      ),

      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text( // plch
                  'Session paused',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFFb05530),
                  ),
                ),
        
                //Space
        
                Text(
                  '25:00 • Focus',
                  style: TextStyle(
                    color: Color(0xFFb05530),
                  )
                ),
              ]
            ),
        
            Spacer(),
        
            TextButton(
              onPressed:() {
                // func
              },
              style: TextButton.styleFrom(
                backgroundColor: Color(0xFFFF8C69),
              ),
              child: Text(
                'Resume',
                style: TextStyle(
                  color: Colors.white,
                )
              )
            )
          ]
          
        ),
      )
    );
  }
}