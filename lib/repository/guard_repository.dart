import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class GuardRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> saveProfile(String name) async {
    final uid = _auth.currentUser!.uid;

    await _firestore.collection('guards').doc(uid).set({
      'name': name,
      'phone': _auth.currentUser!.phoneNumber,
      'isOnline': false,
      'latitude': null,
      'longitude': null,
    });
  }

  Future<void> updateOnlineStatus(bool isOnline) async {
    final uid = _auth.currentUser!.uid;

    await _firestore.collection('guards').doc(uid).update({
      'isOnline': isOnline,
    });
  }
}