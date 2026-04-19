import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../services/firestore_service.dart';

class AddEditScreen extends StatefulWidget {
  final Task? task;
  const AddEditScreen({super.key, this.task});

  @override
  State<AddEditScreen> createState() => _AddEditScreenState();
}

class _AddEditScreenState extends State<AddEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final FirestoreService fs = FirestoreService();

  late TextEditingController _titleCtrl;
  late TextEditingController _descCtrl;
  DateTime? _dueDate;
  String _category = 'General';
  int _priority = 1;

  @override
  void initState() {
    super.initState();
    final t = widget.task;
    _titleCtrl = TextEditingController(text: t?.title ?? '');
    _descCtrl = TextEditingController(text: t?.description ?? '');
    _dueDate = t?.dueDate;
    _category = t?.category ?? 'General';
    _priority = t?.priority ?? 1;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 5),
    );

    if (picked != null) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_dueDate ?? now),
      );

      setState(() {
        _dueDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
          time?.hour ?? 12,
          time?.minute ?? 0,
        );
      });
    }
  }

  void _save() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      if (widget.task == null) {
        final newTask = Task(
          id: '',
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          dueDate: _dueDate,
          category: _category,
          priority: _priority,
          isCompleted: false,
          createdAt: DateTime.now(),
        );

        await fs.addTask(newTask);

      } else {
        final t = widget.task!;
        final edited = Task(
          id: t.id,
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          dueDate: _dueDate,
          category: _category,
          priority: _priority,
          isCompleted: t.isCompleted,
          createdAt: t.createdAt,
        );

        await fs.updateTask(edited);
      }

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Błąd: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.task != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? 'Edytuj zadanie' : 'Dodaj zadanie')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleCtrl,
                decoration: const InputDecoration(labelText: 'Tytuł'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Wpisz tytuł' : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _descCtrl,
                decoration: const InputDecoration(labelText: 'Opis (opcjonalnie)'),
                maxLines: 3,
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: Text(
                      _dueDate == null
                          ? 'Brak daty'
                          : DateFormat.yMMMd().add_Hm().format(_dueDate!),
                    ),
                  ),
                  TextButton.icon(
                    icon: const Icon(Icons.calendar_today),
                    label: const Text('Wybierz datę'),
                    onPressed: _pickDate,
                  ),
                ],
              ),

              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _category,
                items: const [
                  DropdownMenuItem(value: 'General', child: Text('General')),
                  DropdownMenuItem(value: 'Praca', child: Text('Praca')),
                  DropdownMenuItem(value: 'Dom', child: Text('Dom')),
                  DropdownMenuItem(value: 'Studia', child: Text('Studia')),
                  DropdownMenuItem(value: 'Pilne', child: Text('Pilne')),
                ],
                onChanged: (v) => setState(() => _category = v ?? 'General'),
                decoration: const InputDecoration(labelText: 'Kategoria'),
              ),

              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                value: _priority,
                items: const [
                  DropdownMenuItem(value: 1, child: Text('Niski')),
                  DropdownMenuItem(value: 2, child: Text('Średni')),
                  DropdownMenuItem(value: 3, child: Text('Wysoki')),
                ],
                onChanged: (v) => setState(() => _priority = v ?? 1),
                decoration: const InputDecoration(labelText: 'Priorytet'),
              ),

              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _save,
                child: Text(isEditing ? 'Zapisz zmiany' : 'Dodaj zadanie'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
