import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../services/firestore_service.dart';
import '../models/task.dart';
import 'package:intl/intl.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final FirestoreService fs = FirestoreService();
  DateTime _focused = DateTime.now();
  DateTime? _selected;

  List<Task> _getTasksForDay(DateTime day, List<Task> allTasks) {
    final d = DateTime(day.year, day.month, day.day);
    return allTasks.where((t) {
      if (t.dueDate == null) return false;
      final taskDay = DateTime(t.dueDate!.year, t.dueDate!.month, t.dueDate!.day);
      return taskDay == d;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kalendarz')),
      body: StreamBuilder<List<Task>>(
        stream: fs.tasksStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final allTasks = snapshot.data ?? [];

          return Column(
            children: [
              TableCalendar(
                firstDay: DateTime.utc(2020, 1, 1),
                lastDay: DateTime.utc(2035, 12, 31),
                focusedDay: _focused,
                selectedDayPredicate: (d) => _selected != null && isSameDay(_selected, d),
                onDaySelected: (selected, focused) {
                  setState(() {
                    _selected = selected;
                    _focused = focused;
                  });
                },
                eventLoader: (day) => _getTasksForDay(day, allTasks),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: _selected == null
                    ? const Center(child: Text('Wybierz dzień aby zobaczyć zadania'))
                    : ListView(
                        children: _getTasksForDay(_selected!, allTasks).map((t) {
                          return ListTile(
                            title: Text(t.title),
                            subtitle: t.dueDate != null 
                                ? Text(DateFormat.yMMMd().add_Hm().format(t.dueDate!)) 
                                : null,
                          );
                        }).toList(),
                      ),
              )
            ],
          );
        },
      ),
    );
  }
}