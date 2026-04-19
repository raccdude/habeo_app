import 'package:flutter/material.dart';

class ProgressSection extends StatefulWidget {
  const ProgressSection({super.key});

  @override
  State<ProgressSection> createState() => _ProgressSection();
}

class _ProgressSection extends State<ProgressSection> {
  @override
  Widget build(BuildContext context) {
    return Container(
        height: 100,
        width: 330,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: Color(0xFFEAE9FF),
            width: 1.5,
          ),
        ),
    );
  }
}