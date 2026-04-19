import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';

class TaskTile extends StatelessWidget {
  final Task task;
  final ValueChanged<bool> onToggle;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const TaskTile({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onDelete,
    required this.onEdit,
  });

  Color _categoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'praca':
        return Colors.blue.shade200;
      case 'dom':
        return Colors.green.shade200;
      case 'studia':
        return Colors.purple.shade200;
      case 'pilne':
        return Colors.red.shade200;
      default:
        return Colors.grey.shade200;
    }
  }

  Widget _priorityDot(int p) {
    Color c = p == 3 ? Colors.red : (p == 2 ? Colors.orange : Colors.green);
    return Container(width: 12, height: 12, decoration: BoxDecoration(color: c, shape: BoxShape.circle));
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(task.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        padding: const EdgeInsets.only(right: 20),
        alignment: Alignment.centerRight,
        color: Colors.red,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: ListTile(
          leading: Checkbox(
            value: task.isCompleted,
            onChanged: (v) => onToggle(v ?? false),
          ),
          title: Text(
            task.title,
            style: TextStyle(
              decoration: task.isCompleted ? TextDecoration.lineThrough : null,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (task.dueDate != null)
                Text(DateFormat.yMMMd().add_Hm().format(task.dueDate!)),
              const SizedBox(height: 4),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _categoryColor(task.category),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(task.category, style: const TextStyle(fontSize: 12)),
                  ),
                  const SizedBox(width: 8),
                  _priorityDot(task.priority),
                ],
              ),
            ],
          ),
          trailing: IconButton(
            icon: const Icon(Icons.edit),
            onPressed: onEdit,
          ),
        ),
      ),
    );
  }
}
