import 'package:flutter/material.dart';
import 'package:habeo_app/controllers/timer_controller.dart';
import 'package:habeo_app/services/notification_service.dart';
import 'package:habeo_app/utils/spacing.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final timerCtrlr = TimerController.instance;

  int focusMin = 25;
  int focusSec = 0;
  int shortBreakMin = 5;
  int shortBreakSec = 0;
  int longBreakMin = 30;
  int longBreakSec = 0;

  bool enableNotifications = true;
  bool streakReminders = true;
  bool deadlineAlerts = true;
  bool sessionAlerts = true;
  bool darkMode = false;

  late FixedExtentScrollController focusMinCtrl;
  late FixedExtentScrollController focusSecCtrl;

  late FixedExtentScrollController shortBreakMinCtrl;
  late FixedExtentScrollController shortBreakSecCtrl;

  late FixedExtentScrollController longBreakMinCtrl;
  late FixedExtentScrollController longBreakSecCtrl;

  @override
  void initState() {
    super.initState();
    loadData();
    // Sync toggle state FROM the global notification service
    final svc = NotificationService.instance;
    enableNotifications = svc.notificationsEnabled;
    streakReminders = svc.streakRemindersEnabled;
    deadlineAlerts = svc.deadlineAlertsEnabled;
    sessionAlerts = svc.sessionAlertsEnabled;
  }

  Future<void> loadData() async {
    await timerCtrlr.loadSettings();

    if (!mounted) return;

    setState(() {
      focusMin = timerCtrlr.focusMin;
      focusSec = timerCtrlr.focusSec;

      shortBreakMin = timerCtrlr.shortBreakMin;
      shortBreakSec = timerCtrlr.shortBreakSec;

      longBreakMin = timerCtrlr.longBreakMin;
      longBreakSec = timerCtrlr.longBreakSec;
    });
  }

  // Propagate toggle changes to the global service immediately (REQ-55)
  void _updateNotifService() {
    final svc = NotificationService.instance;
    svc.notificationsEnabled = enableNotifications;
    svc.streakRemindersEnabled = streakReminders;
    svc.deadlineAlertsEnabled = deadlineAlerts;
    svc.sessionAlertsEnabled = sessionAlerts;
  }

  Future<void> saveSettings() async {
    //  NOTE: push UI values to controller
    timerCtrlr.focusMin = focusMin;
    timerCtrlr.focusSec = focusSec;

    timerCtrlr.shortBreakMin = shortBreakMin;
    timerCtrlr.shortBreakSec = shortBreakSec;

    timerCtrlr.longBreakMin = longBreakMin;
    timerCtrlr.longBreakSec = longBreakSec;

    await timerCtrlr.saveSettings(); //  NOTE: Save to storage
    timerCtrlr.applyLatestSettings();

    if (!mounted)
      return; //  NOTE: Stops execution if widget is no longer in the widget tree (prevents crashes after async gaps)

    Navigator.pop(context);
  }

  void openTimePicker(String type) {
    int tempMin;
    int tempSec;
    int minMinutes;
    int maxMinutes;

    if (type == "Focus") {
      minMinutes = 25;
      maxMinutes = 90;
      tempMin = focusMin.clamp(minMinutes, maxMinutes);
      tempSec = focusSec;
    } else if (type == "Short Break") {
      minMinutes = 5;
      maxMinutes = 30;
      tempMin = shortBreakMin.clamp(minMinutes, maxMinutes);
      tempSec = shortBreakSec;
    } else {
      minMinutes = 15;
      maxMinutes = 45;
      tempMin = longBreakMin.clamp(minMinutes, maxMinutes);
      tempSec = longBreakSec;
    }

    final minCtrl = FixedExtentScrollController(initialItem: tempMin);
    final secCtrl = FixedExtentScrollController(initialItem: tempSec);

    showModalBottomSheet(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    "$type Timer",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),

                  const Spacing(height: 20),

                  buildTimePicker(
                    minMinutes: minMinutes,
                    maxMinutes: maxMinutes,
                    minutes: tempMin,
                    seconds: tempSec,
                    minCtrl: minCtrl,
                    secCtrl: secCtrl,
                    onMinuteChanged: (minutes) =>
                        setModalState(() => tempMin = minutes),
                    onSecondChanged: (seconds) =>
                        setModalState(() => tempSec = seconds),
                  ),

                  ElevatedButton(
                    onPressed: () async {
                      setState(() {
                        if (type == "Focus") {
                          focusMin = tempMin.clamp(minMinutes, maxMinutes);
                          focusSec = tempSec.clamp(0, 59);
                        } else if (type == "Short Break") {
                          shortBreakMin = tempMin.clamp(minMinutes, maxMinutes);
                          shortBreakSec = tempSec.clamp(0, 59);
                        } else {
                          longBreakMin = tempMin.clamp(minMinutes, maxMinutes);
                          longBreakSec = tempSec.clamp(0, 59);
                        }
                      });

                      timerCtrlr.focusMin = focusMin;
                      timerCtrlr.focusSec = focusSec;

                      timerCtrlr.shortBreakMin = shortBreakMin;
                      timerCtrlr.shortBreakSec = shortBreakSec;

                      timerCtrlr.longBreakMin = longBreakMin;
                      timerCtrlr.longBreakSec = longBreakSec;

                      await timerCtrlr.saveSettings();

                      if (!context.mounted) return;
                      Navigator.pop(context);
                    },
                    child: const Text("Done"),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void openSessionPicker() {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return SizedBox(
          height: 300,
          child: ListWheelScrollView.useDelegate(
            itemExtent: 50,
            physics: const FixedExtentScrollPhysics(),
            controller: FixedExtentScrollController(
              initialItem: timerCtrlr.sessionsPerCycle - 2,
            ),
            onSelectedItemChanged: (index) async {
              setState(() {
                timerCtrlr.sessionsPerCycle = index + 2; //  NOTE: 2-4 sessions
              });
              await timerCtrlr
                  .saveSettings(); //  NOTE: Force save sessions per cycle
            },
            childDelegate: ListWheelChildBuilderDelegate(
              childCount: 3,
              builder: (context, index) {
                final value = index + 2;

                return Center(
                  child: Text("$value", style: const TextStyle(fontSize: 18)),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget buildTimePicker({
    required int minMinutes,
    required int maxMinutes,
    required int minutes,
    required int seconds,
    required FixedExtentScrollController minCtrl,
    required FixedExtentScrollController secCtrl,
    required Function(int) onMinuteChanged,
    required Function(int) onSecondChanged,
  }) {
    return Row(
      children: [
        Expanded(
          //  FOR MINUTES
          child: SizedBox(
            height: 120,
            child: ListWheelScrollView.useDelegate(
              itemExtent: 40,
              physics: const FixedExtentScrollPhysics(),
              controller: minCtrl,
              onSelectedItemChanged: (index) {
                onMinuteChanged(index + minMinutes);
              },
              childDelegate: ListWheelChildBuilderDelegate(
                childCount:
                    maxMinutes -
                    minMinutes +
                    1, //  NOTE: fixed number of items, from minMinutes to maxMinutes
                builder: (context, index) {
                  final value = index + minMinutes;

                  return Center(
                    child: Text(
                      value.toString().padLeft(2, '0'),
                      style: const TextStyle(fontSize: 16),
                    ),
                  );
                },
              ),
            ),
          ),
        ),

        const Text(":", style: TextStyle(fontSize: 18)),

        Expanded(
          //  FOR SECONDS
          child: SizedBox(
            height: 120,
            child: ListWheelScrollView.useDelegate(
              itemExtent: 40,
              physics: const FixedExtentScrollPhysics(),
              controller: secCtrl,
              onSelectedItemChanged: onSecondChanged,
              childDelegate: ListWheelChildBuilderDelegate(
                childCount: 60,
                builder: (context, index) {
                  return Center(
                    child: Text(
                      index.toString().padLeft(2, '0'),
                      style: const TextStyle(fontSize: 16),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: Color(0xFFF5F6FA),
      appBar: AppBar(title: const Text("Settings")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          sectionTitle("Notifications"),
          settingsCard([
            slTile("Enable notifications", enableNotifications, (value) {
              setState(() {
                enableNotifications = value;
              });
              _updateNotifService();
            }),

            slTile("Streak reminders", streakReminders, (value) {
              setState(() {
                streakReminders = value;
              });
              _updateNotifService();
            }),

            slTile("Deadline alerts", deadlineAlerts, (value) {
              setState(() {
                deadlineAlerts = value;
              });
              _updateNotifService();
            }),

            slTile("Session alerts", sessionAlerts, (value) {
              setState(() {
                sessionAlerts = value;
              });
              _updateNotifService();
            }),
          ]),

          const Spacing(height: 20),

          sectionTitle("Sessions"),
          settingsCard([
            navigationTile(
              "Focus timer",
              timerCtrlr.formatTimeStatic(focusMin, focusSec),
              () => openTimePicker("Focus"),
            ),

            navigationTile(
              "Short break timer",
              timerCtrlr.formatTimeStatic(shortBreakMin, shortBreakSec),
              () => openTimePicker("Short Break"),
            ),

            navigationTile(
              "Long break timer",
              timerCtrlr.formatTimeStatic(longBreakMin, longBreakSec),
              () => openTimePicker("Long Break"),
            ),
            navigationTile(
              "Sessions per cycle",
              timerCtrlr.sessionsPerCycle.toString(),
              openSessionPicker,
            ),
          ]),

          const Spacing(height: 20),

          sectionTitle("Appearance & Data"),
          settingsCard([
            slTile("Dark mode", darkMode, (value) {
              setState(() {
                darkMode = value;
              });
            }),
          ]),
        ],
      ),
    );
  }
}

Widget sectionTitle(String title) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      title,
      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
    ),
  );
}

Widget settingsCard(List<Widget> children) {
  return Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(children: children),
  );
}

Widget slTile(String title, bool value, Function(bool) onChanged) {
  return SwitchListTile(
    title: Text(title),
    value: value,
    onChanged: onChanged,

    activeThumbColor: Colors.white,
    activeTrackColor: Color(0xFF6C63FF),
    inactiveThumbColor: Colors.grey,
    inactiveTrackColor: Colors.white,
  );
}

Widget navigationTile(String title, String value, VoidCallback onTap) {
  return ListTile(
    title: Text(title),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(value, style: const TextStyle(color: Colors.grey)),
        const Icon(Icons.chevron_right),
      ],
    ),
    onTap: onTap,
  );
}
