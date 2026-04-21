import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

class CalendarSection extends StatefulWidget {
  const CalendarSection({super.key});

  @override
  State<CalendarSection> createState() => _CalendarSectionState();
}

class _CalendarSectionState extends State<CalendarSection> {
  DateTime focusedDay = DateTime.now();
  DateTime? selectedDay;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 430,
      //margin: EdgeInsets.symmetric(horizontal: 20), crtrl outside space
      width: 330,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Color(0xFFEAE9FF),
          width: 1.5,
        ),
      ),
    
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: TableCalendar(
          calendarStyle: CalendarStyle(
            defaultTextStyle: TextStyle( // plcsh
              fontSize: 14, // default
              color: Theme.of(context).colorScheme.onSurface,
            ),
      
            todayDecoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              shape: BoxShape.circle,
            ),

            selectedDecoration: BoxDecoration(
              color: Color(0xFF9990ff),
              shape: BoxShape.circle,
            ),

            markerDecoration: BoxDecoration(
              color: Color(0xFFB8B5FF),
              shape: BoxShape.circle,
            ),

            outsideDaysVisible: false,
          ),
          
          headerStyle: HeaderStyle( // HEADER
            formatButtonVisible: false,
            titleCentered: true,
            titleTextStyle: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Color(0xFF1E1B4B),
            ),
          ),
          
          daysOfWeekStyle: DaysOfWeekStyle( // plcsh
            weekdayStyle: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
            ),
            weekendStyle: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
            )
          ),
        
          firstDay: DateTime(2020),
          lastDay: DateTime(2030),
          focusedDay: focusedDay,
        
          selectedDayPredicate: (day) {
            return isSameDay(selectedDay, day);
          },
        
          onDaySelected: (selected, focused) {
            setState(() {
              selectedDay = selected;
              focusedDay = focused;
            });
          }
        ),
      )
    );
  }
}