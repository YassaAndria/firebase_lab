import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/task_model.dart';

class TaskService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _userId => _auth.currentUser?.uid;

  Future<List<TaskModel>> getTodos() async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('tasks')
          .where('userId', isEqualTo: _userId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        return TaskModel(
          id: doc.id,
          title: data['title'],
          isCompleted: data['isCompleted'],
          description: data['description'],
        );
      }).toList();
    } catch (e) {
      print(e);
      return [];
    }
  }

  Future<void> addTodos({required String title, String? description}) async {
    if (_userId == null) return;
    try {
      await _firestore.collection('tasks').add({
        "title": title,
        "description": description,
        "isCompleted": false,
        "userId": _userId,
        "createdAt": FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print(e);
    }
  }

  Future<void> stutsTodos(String id, {required bool isCompleted}) async {
    try {
      await _firestore.collection('tasks').doc(id).update({
        "isCompleted": isCompleted,
      });
    } catch (e) {
      print(e);
    }
  }

  Future<void> updateTodos(
    String id, {
    required String title,
    String? description,
  }) async {
    try {
      await _firestore.collection('tasks').doc(id).update({
        "title": title,
        "description": description,
      });
    } catch (e) {
      print(e);
    }
  }

  Future<void> deleteTodos(String id) async {
    try {
      await _firestore.collection('tasks').doc(id).delete();
    } catch (e) {
      print(e);
    }
  }

  Future<TaskModel?> getbyIdTodo(String id) async {
    try {
      DocumentSnapshot<Map<String, dynamic>> doc = await _firestore
          .collection('tasks')
          .doc(id)
          .get();
      if (!doc.exists) return null;

      Map<String, dynamic> data = doc.data()!;
      return TaskModel(
        id: doc.id,
        title: data['title'],
        isCompleted: data['isCompleted'],
        description: data['description'],
      );
    } catch (e) {
      print(e);
      return null;
    }
  }
}
