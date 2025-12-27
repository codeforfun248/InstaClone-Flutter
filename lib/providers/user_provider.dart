import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart' as model;

class UserProvider with ChangeNotifier {
  model.User? _user;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  model.User? get getUser => _user;

  Future<void> refreshUser() async {
    User? currentUser = _auth.currentUser;
    if (currentUser != null) {
      DocumentSnapshot snap = await _firestore
          .collection('users')
          .doc(currentUser.uid)
          .get();

      _user = model.User.fromSnap(snap);
      notifyListeners();
    }
  }
}