import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  // ---------------------------------------------------------------------------
  // Login
  // ---------------------------------------------------------------------------
  Future<String> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      return 'success';
    } on FirebaseAuthException catch (e) {
      debugPrint("Login Error Code: ${e.code}");
      return e.code;
    } catch (e) {
      // Catching the Pigeon cast error specifically
      if (e.toString().contains('PigeonUserDetails')) {
        debugPrint("Caught Pigeon cast error, but login likely succeeded.");
        return 'success'; 
      }
      debugPrint("Login Unknown Error: $e");
      return 'unknown-error';
    }
  }

  // ---------------------------------------------------------------------------
  // Register
  // ---------------------------------------------------------------------------
  Future<bool> register({
    required String email,
    required String password,
    required String fullName,
    required String role,
  }) async {
  try {
    UserCredential result = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    if (result.user != null) {
      // We still try to save the user data for the record, 
      // but we don't let a Firestore failure stop the registration.
      try {
       await _firestore.collection('users').doc(result.user!.uid).set({
  'email': email.trim(),
  'fullName': fullName.trim(),
  'role': role.trim(),
  'createdAt': FieldValue.serverTimestamp(),
});
      } catch (e) {
        debugPrint("Optional Firestore write failed: $e");
      }
      return true; // Success because the Auth account was created
    }
    return false;
  } catch (e) {
    debugPrint("Registration Error: $e");
    return false;
  }
}
// ---------------------------------------------------------------------------
  // Password Reset
  // ---------------------------------------------------------------------------

  /// Sends a Firebase password-reset email.
  ///
  /// Returns a user-friendly message string:
  /// - On success → a confirmation message.
  /// - On failure → a human-readable error (never raw exception text).
  Future<String> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return 'success';
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          return 'No account found with this email address.';
        case 'invalid-email':
          return 'The email address is not valid.';
        case 'too-many-requests':
          return 'Too many attempts. Please try again later.';
        default:
          return 'Something went wrong. Please try again.';
      }
    } catch (e) {
      debugPrint("Password Reset Error: $e");
      return 'An unexpected error occurred. Please try again.';
    }
  }


  // ---------------------------------------------------------------------------
  // Fixed Role lookup
  // ---------------------------------------------------------------------------
  Future<String?> getCurrentRole() async {
    try {
      // Use the instance directly to ensure we have the latest auth state
      User? user = FirebaseAuth.instance.currentUser;
      
      if (user == null) {
        debugPrint("getCurrentRole: No user logged in.");
        return null;
      }

      debugPrint("Fetching role for UID: ${user.uid}");

      DocumentSnapshot doc = await _firestore
          .collection('users')
          .doc(user.uid)
          .get()
          .timeout(const Duration(seconds: 5)); // Prevent infinite hanging

      if (doc.exists && doc.data() != null) {
        final data = doc.data() as Map<String, dynamic>;
        return data['role'] as String?;
      } else {
        debugPrint("getCurrentRole: Document does not exist in Firestore.");
        return null;
      }
    } catch (e) {
      debugPrint("Error in getCurrentRole: $e");
      // If Firestore fails (permissions or network), return a default to avoid blocking login
      return null; 
    }
  }

  Future<void> logout() async => await _auth.signOut();

  // ---------------------------------------------------------------------------
  // Get Current User Info
  // ---------------------------------------------------------------------------
  Future<String?> getCurrentName() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user == null) return null;

      DocumentSnapshot doc = await _firestore
          .collection('users')
          .doc(user.uid)
          .get()
          .timeout(const Duration(seconds: 5));

      if (doc.exists && doc.data() != null) {
        final data = doc.data() as Map<String, dynamic>;
        return data['fullName'] as String?;
      }
      return null;
    } catch (e) {
      debugPrint("Error in getCurrentName: $e");
      return null;
    }
  }

  Future<String?> getCurrentEmail() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      return user?.email;
    } catch (e) {
      debugPrint("Error in getCurrentEmail: $e");
      return null;
    }
  }
}