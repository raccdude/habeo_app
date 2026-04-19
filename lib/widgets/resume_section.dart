import 'package:flutter/material.dart';

class ResumeSection extends StatelessWidget {
  const ResumeSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      width: 330,
      decoration: BoxDecoration(
        color: Color(0xFFfff0eb),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Color(0xFFFFCBB5),
          width: 1.5,
        ),
      ) 
    );
  }
}