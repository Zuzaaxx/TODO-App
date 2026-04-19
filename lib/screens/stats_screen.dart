import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../models/task.dart';
import 'package:intl/intl.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});
  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  final FirestoreService fs = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Statystyki')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: StreamBuilder<List<Task>>(
          stream: fs.tasksStream(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            
            final tasks = snapshot.data ?? [];
            final total = tasks.length;
            final completed = tasks.where((t) => t.isCompleted).length;
            final pending = total - completed;
            final highPriority = tasks.where((t) => t.priority == 3).length;
            
            final soon = tasks
                .where((t) => t.dueDate != null && t.dueDate!.isAfter(DateTime.now()))
                .toList()
              ..sort((a, b) => a.dueDate!.compareTo(b.dueDate!));
            final next3 = soon.take(3).toList();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Łącznie zadań: $total', style: const TextStyle(fontSize: 18)),
                Text('Ukończone: $completed', style: const TextStyle(fontSize: 18)),
                Text('Oczekujące: $pending', style: const TextStyle(fontSize: 18)),
                Text('Wysoki priorytet: $highPriority', style: const TextStyle(fontSize: 18)),
                const SizedBox(height: 20),
                const Text('Najbliższe deadline\'y:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                if (next3.isEmpty) const Text('Brak nadchodzących terminów'),
                for (var t in next3)
                  ListTile(
                    title: Text(t.title),
                    subtitle: t.dueDate != null 
                        ? Text(DateFormat.yMMMd().add_Hm().format(t.dueDate!)) 
                        : const Text('Brak daty'),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}