import 'package:flutter/material.dart';

class BreakSessionScreen extends StatefulWidget {
  const BreakSessionScreen({super.key});

  @override
  State<BreakSessionScreen> createState() => _BreakSessionScreenState();
}

class _BreakSessionScreenState extends State<BreakSessionScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Break Session',
        ),
      ),
    );
  }
}