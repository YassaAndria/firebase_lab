import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_project/data/models/task_model.dart';

class TaskService {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseAuth auth = FirebaseAuth.instance;

  String? get uid => auth.currentUser?.uid;

  Stream<QuerySnapshot> getTodosStream() {
    return firestore
        .collection('/tasks')
        .where('userId', isEqualTo: uid)
        .snapshots();
  }

  Future<List<TaskModel>> getTodolist() async {
    try {
      QuerySnapshot snapshot = await firestore
          .collection('/tasks')
          .where('userId', isEqualTo: uid)
          .get();

      return snapshot.docs.map((doc) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        return TaskModel(
          id: doc.id,
          title: data['title'] ?? '',
          isCompleted: data['isCompleted'] ?? false,
          description: data['description'],
        );
      }).toList();
    } catch (e) {
      print(e);
      return [];
    }
  }

  Future<void> addTodos({required String title, String? dos}) async {
    if (uid == null) return; // Prevent adding unauthenticated tasks
    try {
      await firestore.collection('/tasks').add({
        "title": title,
        "description": dos,
        "isCompleted": false,
        "userId": uid,
      });
    } catch (e) {
      print(e);
    }
  }

  Future<void> stutsTodos(String id, {required bool isCompleted}) async {
    try {
      await firestore.collection('/tasks').doc(id).update({
        "isCompleted": isCompleted,
      });
    } catch (e) {
      print(e);
    }
  }

  Future<void> updateTodo(
    String id, {
    required String title,
    String? dos,
  }) async {
    try {
      await firestore.collection('/tasks').doc(id).update({
        "title": title,
        "description": dos,
      });
    } catch (e) {
      print(e);
    }
  }

  Future<void> deleteTodos(String id) async {
    try {
      await firestore.collection('/tasks').doc(id).delete();
    } catch (e) {
      print(e);
    }
  }

  Future<TaskModel?> getbyIdTodo(String id) async {
    try {
      DocumentSnapshot<Map<String, dynamic>> doc = await firestore
          .collection('/tasks')
          .doc(id)
          .get();
      Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
      return TaskModel(
        id: doc.id,
        title: data['title'] ?? '',
        isCompleted: data['isCompleted'] ?? false,
        description: data['description'],
      );
    } catch (e) {
      print(e);
      return null;
    }
  }
}
