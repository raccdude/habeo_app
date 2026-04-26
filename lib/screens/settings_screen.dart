import 'package:flutter/material.dart';
import 'package:habeo_app/controllers/timer_controller.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final timerCtrlr = TimerController.instance;

  late TextEditingController focusString;
  late TextEditingController shortBreakString;
  late TextEditingController longBreakString;

  @override
  void initState() {
    super.initState();

    // NOTE: preload current values
    focusString = TextEditingController(text: timerCtrlr.focusMinutes.toString());
    shortBreakString= TextEditingController(text: timerCtrlr.shortBreakMinutes.toString());
    longBreakString = TextEditingController(text: timerCtrlr.longBreakMinutes.toString());
  }

  void saveSettings() {
    final focus = int.tryParse(focusString.text);
    final shortBreak = int.tryParse(shortBreakString.text);
    final longBreak = int.tryParse(longBreakString.text);

    if (focus == null || shortBreak == null || longBreak == null) {
      showError("Please enter valid numbers");
      return;
    }

    // NOTE: For timer limits
    if (focus < 1 || focus > 90 || shortBreak < 1 || shortBreak > 30 || longBreak < 1 || longBreak > 60) {
      showError("Minutes out of valid range");
      return;
    }

    timerCtrlr.focusMinutes = focus;
    timerCtrlr.shortBreakMinutes = shortBreak;
    timerCtrlr.longBreakMinutes = longBreak;

    timerCtrlr.pauseTimer();
    timerCtrlr.resetFocus();

    Navigator.pop(context);
  }

  void showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message)),
    );
  }

  Widget buildField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    focusString.dispose();
    shortBreakString.dispose();
    longBreakString.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            buildField("Focus Minutes", focusString),
            buildField("Short Break Minutes", shortBreakString),
            buildField("Long Break Minutes", longBreakString),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: saveSettings,
              child: const Text("Save"),
            ),
          ],
        ),
      ),
    );
  }
}