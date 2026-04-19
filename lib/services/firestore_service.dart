import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task.dart';

class FirestoreService {
  final CollectionReference tasksRef =
      FirebaseFirestore.instance.collection('tasks');

  Stream<List<Task>> tasksStream({
    String? filter,
    String sortBy = 'dueDate',
    bool descending = false,
  }) {
    Query q = tasksRef;

    if (filter == 'active') {
      q = q.where('isCompleted', isEqualTo: false);
    } else if (filter == 'completed') {
      q = q.where('isCompleted', isEqualTo: true);
    }

    q = q.orderBy(sortBy, descending: descending);

    return q.snapshots().map(
      (snap) => snap.docs
          .map((d) => Task.fromMap(d.id, d.data() as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<List<Task>> fetchAllTasks() async {
    final snap = await tasksRef.get();
    return snap.docs
        .map((d) => Task.fromMap(d.id, d.data() as Map<String, dynamic>))
        .toList();
  }

  Future<void> addTask(Task task) async {
    await tasksRef.add(task.toMap());
  }

  Future<void> updateTask(Task task) async {
    await tasksRef.doc(task.id).update(task.toMap());
  }

  Future<void> deleteTask(String id) async {
    await tasksRef.doc(id).delete();
  }

  Future<void> toggleComplete(String id, bool value) async {
    await tasksRef.doc(id).update({'isCompleted': value});
  }
}
