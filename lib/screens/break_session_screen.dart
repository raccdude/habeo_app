import 'package:flutter/material.dart';
import 'package:habeo_app/utils/spacing.dart';
import 'package:habeo_app/widgets/water_background.dart';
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

    initBreak();    // NOTE: Start break timer
  }

  Future<void> initBreak() async {
    await timerCtrlr.loadSettings();
    timerCtrlr.applyLatestSettings();     
    timerCtrlr.resetBreak(widget.isLong);
    timerCtrlr.startTimer(() {
      setState(() {});
    }, skipBreak);    // NOTE: When break has ended, goes back to focus session screen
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
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final onSurface = theme.colorScheme.onSurface;
    final progress = timerCtrlr.breakProgress;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F6FF),
      body: Stack(
        children: [
          Positioned.fill(
            child: WaterBackground(
              progress: progress,
              color: primary,
              mode: WaterMode.drain,
            ),
          ),

          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Spacing(height:40),

                Text(
                  widget.isLong ? "LONG BREAK" : "SHORT BREAK",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: onSurface,
                  ),
                ),

                const Spacing(height:40),

                Container(
                  height: 125,
                  width: 250,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    timerCtrlr.formatTimer(),
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: onSurface,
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
        ]
      ),
    );
  }
}