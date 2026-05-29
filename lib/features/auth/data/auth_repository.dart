import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthRepository {
  const AuthRepository({
    required FirebaseAuth auth,
    required FirebaseFirestore firestore,
  }) : _auth = auth,
       _firestore = firestore;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<void> signIn({required String email, required String password}) async {
    await _auth.signInWithEmailAndPassword(
      email: _normalizeEmail(email),
      password: password,
    );
  }

  Future<void> sendPasswordResetEmail({required String email}) async {
    await _auth.sendPasswordResetEmail(email: _normalizeEmail(email));
  }

  Future<bool> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final normalizedFullName = fullName.trim();
    final normalizedEmail = _normalizeEmail(email);

    final credential = await _auth.createUserWithEmailAndPassword(
      email: normalizedEmail,
      password: password,
    );

    await credential.user?.updateDisplayName(normalizedFullName);

    try {
      await _saveUserProfile(
        user: credential.user!,
        fullName: normalizedFullName,
        email: normalizedEmail,
      );
      return true;
    } on FirebaseException catch (error) {
      debugPrint(
        'Firestore user profile write failed: ${error.code} ${error.message}',
      );
      return false;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  String _normalizeEmail(String email) => email.trim();

  Future<void> _saveUserProfile({
    required User user,
    required String fullName,
    required String email,
  }) {
    final username = _buildUsername(fullName, email);
    return _firestore.collection('users').doc(user.uid).set({
      'uid': user.uid,
      'fullName': fullName,
      'email': email,
      'username': username,
      'bio': '',
      'photoUrl': '',
      'photoPublicId': '',
      'photoDeleteToken': '',
      'photoUploadedAtMillis': 0,
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  String _buildUsername(String fullName, String email) {
    final source = fullName.trim().isNotEmpty ? fullName : email;
    final cleaned = source
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
    return '@${cleaned.isEmpty ? 'watchly_user' : cleaned}';
  }
}
