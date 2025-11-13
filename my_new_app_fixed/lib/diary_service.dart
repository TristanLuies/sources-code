import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class DiaryService with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;

  Stream<QuerySnapshot> getEntries() {
    return _firestore
        .collection('users')
        .doc(currentUser!.uid)
        .collection('diaries')
        .orderBy('date', descending: true)
        .snapshots();
  }

  Future<DocumentReference> addEntry(String content) {
    return _firestore
        .collection('users')
        .doc(currentUser!.uid)
        .collection('diaries')
        .add({
      'content': content,
      'date': Timestamp.now(),
    });
  }

  Future<void> updateEntry(String docId, String content) {
    return _firestore
        .collection('users')
        .doc(currentUser!.uid)
        .collection('diaries')
        .doc(docId)
        .update({
      'content': content,
    });
  }

  Future<void> deleteEntry(String docId) {
    return _firestore
        .collection('users')
        .doc(currentUser!.uid)
        .collection('diaries')
        .doc(docId)
        .delete();
  }
}
