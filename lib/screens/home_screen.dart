import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../models/task.dart';
import '../widgets/task_tile.dart';
import 'add_edit_screen.dart';
import 'stats_screen.dart';
import 'calendar_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirestoreService fs = FirestoreService();

  String filter = 'all';
  String sortBy = 'dueDate';
  bool descending = false;
  int currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),

      body: IndexedStack(
        index: currentIndex,
        children: [
          _buildTaskList(),
          const StatsScreen(),
          const CalendarScreen(),
        ],
      ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        selectedItemColor: Colors.green,
        onTap: (index) => setState(() => currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.list), label: 'Lista'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Statystyki'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today), label: 'Kalendarz'),
        ],
      ),

      floatingActionButton: currentIndex == 0
          ? FloatingActionButton(
              backgroundColor: Colors.green,
              child: const Icon(Icons.add),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddEditScreen()),
              ),
            )
          : null,
    );
  }

  AppBar _buildAppBar() {
    if (currentIndex != 0) {
      return AppBar(
        title: Text(currentIndex == 1 ? "Statystyki" : "Kalendarz"),
      );
    }

    return AppBar(
      title: const Text('TODO'),
      actions: [
        PopupMenuButton<String>(
          icon: const Icon(Icons.filter_alt),
          onSelected: (v) => setState(() => filter = v),
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'all', child: Text('Wszystkie')),
            PopupMenuItem(value: 'active', child: Text('Aktywne')),
            PopupMenuItem(value: 'completed', child: Text('Ukończone')),
          ],
        ),
        PopupMenuButton<String>(
          onSelected: (v) => setState(() => sortBy = v),
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'dueDate', child: Text('Sortuj po dacie')),
            PopupMenuItem(value: 'priority', child: Text('Sortuj po priorytecie')),
          ],
        ),
        IconButton(
          icon: Icon(descending ? Icons.arrow_downward : Icons.arrow_upward),
          onPressed: () => setState(() => descending = !descending),
        ),
      ],
    );
  }

  Widget _buildTaskList() {
    return StreamBuilder<List<Task>>(
      stream: fs.tasksStream(
        filter: filter == 'all' ? null : filter,
        sortBy: sortBy,
        descending: descending,
      ),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final tasks = snap.data!;
        if (tasks.isEmpty) {
          return const Center(child: Text("Brak zadań"));
        }

        return ListView.builder(
          itemCount: tasks.length,
          itemBuilder: (_, i) {
            final t = tasks[i];
            return TaskTile(
              task: t,
              onDelete: () => fs.deleteTask(t.id),
              onToggle: (v) => fs.toggleComplete(t.id, v),
              onEdit: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => AddEditScreen(task: t)),
              ),
            );
          },
        );
      },
    );
  }
}
