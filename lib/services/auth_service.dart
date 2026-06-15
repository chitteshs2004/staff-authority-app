import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final GoogleSignIn _googleSignIn = GoogleSignIn();

  // Email validation regex
  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  // Get current user
  static User? get currentUser => _auth.currentUser;

  // Validate email format
  static bool _isValidEmail(String email) {
    return _emailRegex.hasMatch(email.trim());
  }

  // Validate password strength
  static bool _isValidPassword(String password) {
    return password.length >= 6;
  }

  // Sign up with comprehensive validation and error handling
  static Future<bool> signUp({
    required String email,
    required String password,
    required String fullName,
    required String studentId,
    required String department,
  }) async {
    try {
      print('=== SIGNUP PROCESS STARTED ===');
      print('Email: $email');
      print('Full Name: $fullName');
      print('Student ID: $studentId');
      print('Department: $department');

      // Step 1: Validate email format
      if (!_isValidEmail(email)) {
        print('❌ Invalid email format');
        throw 'Please enter a valid email address.';
      }
      print('✅ Email format is valid');

      // Step 2: Validate password strength
      if (!_isValidPassword(password)) {
        print('❌ Password too weak');
        throw 'Password must be at least 6 characters long.';
      }
      print('✅ Password meets requirements');

      // Step 3: Create user account (email existence checked by Firebase)
      print('🚀 Creating Firebase user account...');
      UserCredential? userCredential;

      try {
        userCredential = await _auth.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        print(
            '✅ Firebase user created successfully: ${userCredential.user?.uid}');
      } on FirebaseAuthException catch (e) {
        print('❌ Firebase Auth Error: ${e.code} - ${e.message}');
        if (e.code == 'email-already-in-use') {
          throw 'An account with this email already exists. Please use a different email or try logging in.';
        } else {
          throw _getErrorMessage(e);
        }
      } catch (e) {
        print('❌ Firebase user creation failed: $e');
        // Check if it's the specific type casting error
        if (e.toString().contains('PigeonUserDetails')) {
          print(
              '⚠️ Type casting error detected, but checking if account was created...');
          // Wait a moment for Firebase to process
          await Future.delayed(const Duration(milliseconds: 500));
          // Check if user was actually created
          final currentUser = _auth.currentUser;
          if (currentUser != null) {
            print(
                '✅ Account was created despite type casting error: ${currentUser.uid}');
            // Continue with the rest of the process using the current user
            // We'll handle the display name and Firestore operations directly
            try {
              await currentUser.updateDisplayName(fullName);
              print('✅ Display name updated successfully');
            } catch (e) {
              print('⚠️ Display name update failed (non-critical): $e');
            }

            // Store user data in Firestore
            print('💾 Storing user data in Firestore...');
            try {
              final Map<String, dynamic> userData = {
                'uid': currentUser.uid,
                'email': email.trim(),
                'fullName': fullName,
                'studentId': studentId,
                'department': department,
                'createdAt': DateTime.now().millisecondsSinceEpoch,
                'lastLoginAt': DateTime.now().millisecondsSinceEpoch,
                'isActive': true,
              };

              await _firestore
                  .collection('users')
                  .doc(currentUser.uid)
                  .set(userData);

              print('✅ User data stored in Firestore successfully');
            } catch (firestoreError) {
              print('⚠️ Firestore error (non-critical): $firestoreError');
            }

            print(
                '🎉 SIGNUP PROCESS COMPLETED SUCCESSFULLY (despite type casting error)');
            return true;
          } else {
            throw 'Failed to create account. Please try again.';
          }
        } else {
          throw 'Failed to create account. Please try again.';
        }
      }

      // Step 5: Update display name
      if (userCredential.user != null) {
        try {
          await userCredential.user!.updateDisplayName(fullName);
          print('✅ Display name updated successfully');
        } catch (e) {
          print('⚠️ Display name update failed (non-critical): $e');
        }

        // Step 6: Store user data in Firestore
        print('💾 Storing user data in Firestore...');
        try {
          final Map<String, dynamic> userData = {
            'uid': userCredential.user!.uid,
            'email': email.trim(),
            'fullName': fullName,
            'studentId': studentId,
            'department': department,
            'createdAt': DateTime.now().millisecondsSinceEpoch,
            'lastLoginAt': DateTime.now().millisecondsSinceEpoch,
            'isActive': true,
          };

          await _firestore
              .collection('users')
              .doc(userCredential.user!.uid)
              .set(userData);

          print('✅ User data stored in Firestore successfully');
        } catch (firestoreError) {
          print('⚠️ Firestore error (non-critical): $firestoreError');
          // Continue even if Firestore fails - the account was created successfully
        }
      }

      print('🎉 SIGNUP PROCESS COMPLETED SUCCESSFULLY');
      return true;
    } on FirebaseAuthException catch (e) {
      print('❌ Firebase Auth Error: ${e.code} - ${e.message}');
      throw _getErrorMessage(e);
    } catch (e) {
      print('❌ General Error: $e');
      // Handle the specific type casting error
      if (e.toString().contains('PigeonUserDetails')) {
        print(
            '⚠️ Type casting error detected - but account was likely created successfully');
        // Even if there's a type casting error, the account might have been created
        // Let's check if the user exists
        try {
          final currentUser = _auth.currentUser;
          if (currentUser != null) {
            print('✅ Account was created despite type casting error');
            return true;
          }
        } catch (checkError) {
          print('❌ Could not verify account creation: $checkError');
        }
      }
      throw 'Account creation failed. Please try again.';
    }
  }

  // Sign in with email and password - Direct bypass solution
  static Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    print('=== LOGIN PROCESS STARTED ===');
    print('Email: $email');

    // Step 1: Validate email format
    if (!_isValidEmail(email)) {
      print('❌ Invalid email format');
      throw 'Please enter a valid email address.';
    }
    print('✅ Email format is valid');

    // Step 2: Validate password
    if (password.isEmpty) {
      print('❌ Password is empty');
      throw 'Please enter your password.';
    }
    print('✅ Password provided');

    // Step 3: Direct Firebase sign in with bypass
    print('🚀 Attempting Firebase sign in...');

    try {
      // Attempt sign in
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      print('✅ Firebase sign in completed');
      return true;
    } on FirebaseAuthException catch (e) {
      print('❌ Firebase Auth Error: ${e.code} - ${e.message}');
      throw _getErrorMessage(e);
    } catch (e) {
      print('❌ General error: $e');

      // Always check if user is actually signed in, regardless of error
      print('🔍 Checking if user is actually signed in...');
      await Future.delayed(const Duration(milliseconds: 2000));

      final currentUser = _auth.currentUser;
      print('Current user after error: ${currentUser?.email}');
      print('Expected email: ${email.trim()}');

      if (currentUser != null && currentUser.email == email.trim()) {
        print('✅ Login was successful despite error: ${currentUser.uid}');
        return true;
      } else {
        print('❌ Login failed: ${e.toString()}');
        throw 'Login failed. Please check your email and password.';
      }
    }
  }

  // Sign in with Google - Returns map with 'success' and 'isNewUser' flags
  static Future<Map<String, dynamic>> signInWithGoogle() async {
    try {
      print('=== GOOGLE SIGN IN PROCESS STARTED ===');

      // Trigger the Google Sign-In flow
      print('🚀 Initiating Google Sign-In...');
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        print('❌ Google Sign-In cancelled by user');
        throw 'Google Sign-In was cancelled.';
      }

      print('✅ Google account selected: ${googleUser.email}');

      // Obtain the auth details from the request
      print('🔑 Getting authentication details...');
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      print('✅ Authentication details obtained');

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      print('🔐 Credential created, signing in to Firebase...');

      // Sign in to Firebase with the Google credential
      final UserCredential userCredential =
          await _auth.signInWithCredential(credential);

      print('✅ Firebase sign-in successful: ${userCredential.user?.uid}');

      bool isNewUser = false;

      // Check if this is a new user and store their data in Firestore
      if (userCredential.additionalUserInfo?.isNewUser ?? false) {
        print('📝 New user detected, storing data in Firestore...');
        isNewUser = true;

        final user = userCredential.user;
        if (user != null) {
          try {
            final Map<String, dynamic> userData = {
              'uid': user.uid,
              'email': user.email ?? '',
              'fullName': user.displayName ?? '',
              'studentId': '', // Can be filled later
              'department': '', // Can be filled later
              'photoUrl': user.photoURL ?? '',
              'createdAt': DateTime.now().millisecondsSinceEpoch,
              'lastLoginAt': DateTime.now().millisecondsSinceEpoch,
              'isActive': true,
              'signInMethod': 'google',
            };

            await _firestore.collection('users').doc(user.uid).set(userData);
            print('✅ User data stored in Firestore');
          } catch (firestoreError) {
            print('⚠️ Firestore error (non-critical): $firestoreError');
          }
        }
      } else {
        // Update last login time for existing user
        print('📝 Existing user, updating last login...');
        final user = userCredential.user;
        if (user != null) {
          try {
            await _firestore.collection('users').doc(user.uid).update({
              'lastLoginAt': DateTime.now().millisecondsSinceEpoch,
            });
            print('✅ Last login updated');
          } catch (e) {
            print('⚠️ Last login update failed (non-critical): $e');
          }
        }
      }

      print('🎉 GOOGLE SIGN IN COMPLETED SUCCESSFULLY');
      return {'success': true, 'isNewUser': isNewUser};
    } catch (e) {
      print('❌ Google Sign-In Error: $e');
      throw 'Google Sign-In failed. Please try again.';
    }
  }

  // Sign out
  static Future<void> signOut() async {
    try {
      // Sign out from both Firebase and Google
      await Future.wait([
        _auth.signOut(),
        _googleSignIn.signOut(),
      ]);
      print('User signed out');
    } catch (e) {
      print('Sign out error: $e');
      throw 'Sign out failed. Please try again.';
    }
  }

  // Check if user is signed in
  static bool get isSignedIn => _auth.currentUser != null;

  // Get user data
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
  static String _getErrorMessage(FirebaseAuthException e) {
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
