import 'package:flutter/material.dart';
import 'package:habeo_app/utils/spacing.dart';
import '../controllers/timer_controller.dart';

class BreakSessionScreen extends StatefulWidget {
  final bool isLong;

  const BreakSessionScreen({super.key, required this.isLong});

  @override
  State<BreakSessionScreen> createState() => _BreakSessionScreenState();
}

class _BreakSessionScreenState extends State<BreakSessionScreen> {
  final timerCtrlr = TimerController.instance;

  @override
  void initState() {
    super.initState();
    timerCtrlr.resetBreak(widget.isLong);

    timerCtrlr.startTimer(() {
    setState(() {});
    }, skipBreak);
  }

  void skipBreak() {
    timerCtrlr.pauseTimer();
    timerCtrlr.nextSession();
    timerCtrlr.isFocus = true;
    timerCtrlr.resetFocus();

      if (!mounted) return;
        Navigator.pop(context);  // NOTE: Removes the current screen from the navigation stack so it goes back to focus screen.
  }

  void onFinish() {
    timerCtrlr.pauseTimer();
    timerCtrlr.nextSession();
    timerCtrlr.isFocus = true;
    timerCtrlr.resetFocus();

    Navigator.pop(context);
  }

  void endSession() {
    timerCtrlr.pauseTimer();
    timerCtrlr.resetAll();

      if (!mounted) return;
        Navigator.pop(context);
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F6FF),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Spacing(height:40),

            Text(
              widget.isLong ? "LONG BREAK" : "SHORT BREAK",
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF6E6A8A),
                fontWeight: FontWeight.w600,
              ),
            ),

            const Spacing(height:40),

            Container(
              height: 125,
              width: 250,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                timerCtrlr.formatTimer(),
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const Spacing(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: skipBreak,
                  child: const Text("Skip Break"),
                ),
                const Spacing(width: 10),
                ElevatedButton(
                  onPressed: endSession,
                  child: const Text("End Break"),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}