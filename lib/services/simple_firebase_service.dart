import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SimpleFirebaseService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user
  static User? get currentUser => _auth.currentUser;

  // Sign up with email and password - Simplified version
  static Future<bool> signUp({
    required String email,
    required String password,
    required String fullName,
    required String studentId,
    required String department,
  }) async {
    try {
      print('Starting signup process for: $email');

      // Create user with email and password
      UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      print('User created with UID: ${userCredential.user?.uid}');

      // Update display name
      if (userCredential.user != null) {
        await userCredential.user!.updateDisplayName(fullName);
        print('Display name updated to: $fullName');

        // Store user data in Firestore with simple approach
        try {
          await _firestore
              .collection('users')
              .doc(userCredential.user!.uid)
              .set({
            'uid': userCredential.user!.uid,
            'email': email.trim(),
            'fullName': fullName,
            'studentId': studentId,
            'department': department,
            'createdAt': DateTime.now().millisecondsSinceEpoch,
            'lastLoginAt': DateTime.now().millisecondsSinceEpoch,
            'isActive': true,
          });
          print('User data stored successfully in Firestore');
        } catch (firestoreError) {
          print('Firestore error (non-critical): $firestoreError');
          // Continue even if Firestore fails
        }
      }

      return true;
    } on FirebaseAuthException catch (e) {
      print('Firebase Auth Error: ${e.code} - ${e.message}');
      throw _getAuthErrorMessage(e);
    } catch (e) {
      print('General Error: $e');
      throw 'An unexpected error occurred. Please try again.';
    }
  }

  // Sign in with email and password - Simplified version
  static Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    try {
      print('Starting signin process for: $email');

      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      print('Sign in successful for: ${userCredential.user?.uid}');

      // Update last login time (optional)
      if (userCredential.user?.uid != null) {
        try {
          await _firestore
              .collection('users')
              .doc(userCredential.user!.uid)
              .update({
            'lastLoginAt': DateTime.now().millisecondsSinceEpoch,
          });
        } catch (e) {
          print('Failed to update last login time: $e');
          // Continue even if this fails
        }
      }

      return true;
    } on FirebaseAuthException catch (e) {
      print('Firebase Auth Error: ${e.code} - ${e.message}');
      throw _getAuthErrorMessage(e);
    } catch (e) {
      print('General Error: $e');
      throw 'An unexpected error occurred. Please try again.';
    }
  }

  // Sign out
  static Future<void> signOut() async {
    try {
      await _auth.signOut();
      print('User signed out successfully');
    } catch (e) {
      print('Sign out error: $e');
      throw 'Error signing out. Please try again.';
    }
  }

  // Check if user is signed in
  static bool get isSignedIn => _auth.currentUser != null;

  // Get user data from Firestore
  static Future<Map<String, dynamic>?> getUserData(String uid) async {
    try {
      DocumentSnapshot doc =
          await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        final data = doc.data();
        if (data is Map<String, dynamic>) {
          return data;
        }
      }
      return null;
    } catch (e) {
      print('Error getting user data: $e');
      return null;
    }
  }

  // Handle Firebase Auth exceptions
  static String _getAuthErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email address.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email address.';
      case 'weak-password':
        return 'Password is too weak. Please choose a stronger password.';
      case 'invalid-email':
        return 'Invalid email address. Please check your email.';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';
      case 'too-many-requests':
        return 'Too many failed attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'Email/password accounts are not enabled.';
      case 'invalid-credential':
        return 'Invalid credentials. Please check your email and password.';
      default:
        return 'Authentication failed: ${e.message}';
    }
  }
}
