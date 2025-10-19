import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AuthViewModel extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? _user;
  User? get user => _user;
  bool get isAuthenticated => _user != null;

  AuthViewModel() {
    _auth.authStateChanges().listen((user) {
      _user = user;
      notifyListeners();
    });
  }

  Future<void> signUp(String email, String password, BuildContext context) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = userCredential.user!;
      await _firestore.collection('users').doc(user.uid).set({
        'id': user.uid,
        'displayName': email.split('@')[0],
        'email': email,
        'bio': '',
        'avatarUrl': '',
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('✅ Compte créé avec succès')));
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('❌ ${e.message ?? "Erreur d’inscription"}')));
    }
  }

  Future<void> signIn(String email, String password, BuildContext context) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('✅ Connexion réussie')));
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('❌ ${e.message ?? "Erreur de connexion"}')));
    }
  }

  Future<void> signOut() async => await _auth.signOut();
}
