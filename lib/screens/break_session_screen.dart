import 'package:flutter/material.dart';
import '../controllers/timer_controller.dart';

class BreakSessionScreen extends StatefulWidget {
  final bool isLong;

  const BreakSessionScreen({super.key, required this.isLong});

  @override
  State<BreakSessionScreen> createState() => _BreakSessionScreenState();
}

class _BreakSessionScreenState extends State<BreakSessionScreen> {
  final controller = TimerController.instance;

  @override
  void initState() {
    super.initState();
    controller.resetBreak(widget.isLong);

    controller.startTimer(() {
    setState(() {});
    }, skipBreak);
  }

  void skipBreak() {
    controller.pauseTimer();
    controller.nextCycle();
    controller.isFocus = true;
    controller.resetFocus();

      if (!mounted) return;
        Navigator.pop(context);  // NOTE: Removes the current screen from the navigation stack so it goes back to focus screen.
  }

  void endSession() {
    controller.pauseTimer();
    controller.resetAll();

      if (!mounted) return;
        Navigator.pop(context);
  }

  void onFinish() {
  controller.pauseTimer();
  controller.isFocus = false;

  bool longBreak = controller.cycle == 3;

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => BreakSessionScreen(isLong: longBreak),
    ),
  ).then((_) {
    setState(() {});
    if (!mounted) return;
     Navigator.pop(context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[300],
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height:80),

            Container(
              height: 150,
              width: 300,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(50),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey,
                    offset: Offset(4.0, 4.0),
                    blurRadius: 15.0,
                    spreadRadius: 1.0
                  ),
                  BoxShadow(
                    color: Colors.white,
                    offset: Offset(-4.0, -4.0),
                    blurRadius: 15.0,
                    spreadRadius: 1.0
                  ),
                ]
              ),
              child: Text(
                controller.formatTimer(),
                style: const TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 40),

            Text(
              widget.isLong ? "Long Break": "Short Break",
              style: const TextStyle(fontSize: 20),
            ),

            const SizedBox(height: 30),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: skipBreak,
                  child: const Text("Skip Break"),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: endSession,
                  child: const Text("End Session"),
                ),
              ],
            ),
          ]
        ),
      ),
    );
  }
}