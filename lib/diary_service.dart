import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DiaryService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Get diary entries for the current user
  Stream<QuerySnapshot> getEntries() {
    if (currentUser == null) {
      return const Stream.empty();
    }
    return _firestore
        .collection('users')
        .doc(currentUser!.uid)
        .collection('diaries')
        .orderBy('date', descending: true)
        .snapshots();
  }

  // Add a new diary entry
  Future<DocumentReference> addEntry(String content) async {
    if (currentUser == null) {
      // This case should ideally be handled by the UI, but we throw an error
      // to make it clear that a user must be logged in.
      throw Exception('User must be logged in to add a diary entry.');
    }
    return _firestore
        .collection('users')
        .doc(currentUser!.uid)
        .collection('diaries')
        .add({
      'content': content.trim(),
      'date': Timestamp.now(),
    });
  }

  // Update an existing diary entry
  Future<void> updateEntry(String docId, String newContent) async {
    if (currentUser == null) {
      return;
    }
    await _firestore
        .collection('users')
        .doc(currentUser!.uid)
        .collection('diaries')
        .doc(docId)
        .update({
      'content': newContent.trim(),
      'date': Timestamp.now(), // Update the date on edit
    });
  }

  // Delete a diary entry
  Future<void> deleteEntry(String docId) async {
    if (currentUser == null) {
      return;
    }
    await _firestore
        .collection('users')
        .doc(currentUser!.uid)
        .collection('diaries')
        .doc(docId)
        .delete();
  }
}
