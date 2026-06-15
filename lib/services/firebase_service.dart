import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/staff_member.dart';
import '../models/issue_report.dart';
import 'notification_service.dart';

class FirebaseService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collection names
  static const String _usersCollection = 'users';
  static const String _staffCollection = 'staff_members';
  static const String _allReportsCollection = 'all_reports';
  static const String _staffReportsCollection = 'staff_reports';

  // Sign up with email and password
  static Future<UserCredential?> signUp({
    required String email,
    required String password,
    required String fullName,
    required String studentId,
    required String department,
  }) async {
    try {
      print('Attempting to create user with email: $email');

      // Create user with email and password
      UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      print('User created successfully with UID: ${userCredential.user?.uid}');

      // Update display name
      await userCredential.user?.updateDisplayName(fullName);
      print('Updated display name to: $fullName');

      // Store additional user data in Firestore
      if (userCredential.user?.uid != null) {
        try {
          final userData = <String, dynamic>{
            'uid': userCredential.user!.uid,
            'email': email.trim(),
            'fullName': fullName,
            'studentId': studentId,
            'department': department,
            'createdAt': DateTime.now().toIso8601String(),
            'lastLoginAt': DateTime.now().toIso8601String(),
            'isActive': true,
          };

          await _firestore
              .collection(_usersCollection)
              .doc(userCredential.user!.uid)
              .set(userData);
          print('User data stored in Firestore successfully');
        } catch (firestoreError) {
          print('Firestore error: $firestoreError');
          // Don't throw here, as the user account was created successfully
          // Just log the error and continue
        }
      } else {
        print('Warning: User UID is null, cannot store in Firestore');
      }

      return userCredential;
    } on FirebaseAuthException catch (e) {
      print('Firebase Auth Exception during signup: ${e.code} - ${e.message}');
      throw _handleAuthException(e);
    } catch (e) {
      print('General Exception during signup: $e');
      throw Exception('An unexpected error occurred: $e');
    }
  }

  // Sign in with email and password
  static Future<UserCredential?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      print('Attempting to sign in with email: $email');

      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      print('Sign in successful for user: ${userCredential.user?.uid}');

      // Update last login time
      if (userCredential.user?.uid != null) {
        await _firestore
            .collection(_usersCollection)
            .doc(userCredential.user?.uid)
            .update({
          'lastLoginAt': DateTime.now().toIso8601String(),
        });
        print('Updated last login time in Firestore');

        // Initialize notification service and store FCM token
        try {
          final notificationService = NotificationService();
          await notificationService.initialize();
        } catch (e) {
          print('⚠️ Non-critical: Failed to initialize notifications: $e');
        }
      }

      return userCredential;
    } on FirebaseAuthException catch (e) {
      print('Firebase Auth Exception: ${e.code} - ${e.message}');
      throw _handleAuthException(e);
    } catch (e) {
      print('General Exception: $e');
      throw Exception('An unexpected error occurred: $e');
    }
  }

  // Sign out
  static Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw Exception('Error signing out: $e');
    }
  }

  // Get user data from Firestore
  static Future<Map<String, dynamic>?> getUserData(String uid) async {
    try {
      DocumentSnapshot doc =
          await _firestore.collection(_usersCollection).doc(uid).get();
      if (doc.exists && doc.data() != null) {
        final data = doc.data();
        if (data is Map<String, dynamic>) {
          return data;
        } else {
          print('Warning: Document data is not Map<String, dynamic>');
          return null;
        }
      }
      return null;
    } catch (e) {
      print('Error fetching user data: $e');
      throw Exception('Error fetching user data: $e');
    }
  }

  // Update user data
  static Future<void> updateUserData({
    required String uid,
    required Map<String, dynamic> data,
  }) async {
    try {
      await _firestore.collection(_usersCollection).doc(uid).update(data);
    } catch (e) {
      throw Exception('Error updating user data: $e');
    }
  }

  // Check if user is signed in
  static bool get isSignedIn => _auth.currentUser != null;

  // Get current user info
  static User? get currentUser => _auth.currentUser;

  // Print current auth state for debugging
  static void printAuthState() {
    print('Current user: ${_auth.currentUser?.uid}');
    print('User email: ${_auth.currentUser?.email}');
    print('User display name: ${_auth.currentUser?.displayName}');
    print('Is signed in: $isSignedIn');
  }

  // Get auth state changes stream
  static Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Check if user exists in Firestore
  static Future<bool> userExists(String email) async {
    try {
      QuerySnapshot querySnapshot = await _firestore
          .collection(_usersCollection)
          .where('email', isEqualTo: email.trim())
          .limit(1)
          .get();

      print(
          'User exists query result: ${querySnapshot.docs.length} documents found');
      return querySnapshot.docs.isNotEmpty;
    } catch (e) {
      print('Error checking if user exists: $e');
      return false;
    }
  }

  // Verify user credentials without signing in
  static Future<bool> verifyCredentials(String email, String password) async {
    try {
      // Try to sign in with the credentials
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      // If successful, sign out immediately (we just wanted to verify)
      await _auth.signOut();

      return userCredential.user != null;
    } catch (e) {
      print('Credential verification failed: $e');
      return false;
    }
  }

  // Handle Firebase Auth exceptions
  static String _handleAuthException(FirebaseAuthException e) {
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

  // Reset password
  static Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      throw Exception('Error sending password reset email: $e');
    }
  }

  // Delete user account
  static Future<void> deleteAccount() async {
    try {
      User? user = _auth.currentUser;
      if (user != null) {
        // Delete user data from Firestore
        await _firestore.collection(_usersCollection).doc(user.uid).delete();

        // Delete user account
        await user.delete();
      }
    } catch (e) {
      throw Exception('Error deleting account: $e');
    }
  }

  // ==================== STAFF MANAGEMENT ====================

  /// Initialize staff members in Firestore from sample data
  static Future<void> initializeStaffMembers(
      List<StaffMember> staffMembers) async {
    try {
      print('🔄 Initializing ${staffMembers.length} staff members...');

      for (var staff in staffMembers) {
        await _firestore
            .collection(_staffCollection)
            .doc(staff.id)
            .set(staff.toJson(), SetOptions(merge: true));

        print('✅ Added/Updated staff: ${staff.name}');
      }

      print('✅ All staff members initialized successfully!');
    } catch (e) {
      print('❌ Error initializing staff members: $e');
      throw Exception('Error initializing staff members: $e');
    }
  }

  /// Get all staff members from Firestore
  static Future<List<StaffMember>> getAllStaffMembers() async {
    try {
      QuerySnapshot snapshot =
          await _firestore.collection(_staffCollection).get();

      return snapshot.docs
          .map(
              (doc) => StaffMember.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('❌ Error fetching staff members: $e');
      throw Exception('Error fetching staff members: $e');
    }
  }

  /// Get staff members by department
  static Future<List<StaffMember>> getStaffByDepartment(
      String department) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_staffCollection)
          .where('department', isEqualTo: department)
          .get();

      return snapshot.docs
          .map(
              (doc) => StaffMember.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('❌ Error fetching staff by department: $e');
      throw Exception('Error fetching staff by department: $e');
    }
  }

  /// Get a single staff member by ID
  static Future<StaffMember?> getStaffMemberById(String staffId) async {
    try {
      DocumentSnapshot doc =
          await _firestore.collection(_staffCollection).doc(staffId).get();

      if (doc.exists && doc.data() != null) {
        return StaffMember.fromJson(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print('❌ Error fetching staff member: $e');
      throw Exception('Error fetching staff member: $e');
    }
  }

  /// Stream all staff members (real-time updates)
  static Stream<List<StaffMember>> streamAllStaffMembers() {
    return _firestore.collection(_staffCollection).snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => StaffMember.fromJson(doc.data())).toList());
  }

  /// Stream staff members by department (real-time updates)
  static Stream<List<StaffMember>> streamStaffByDepartment(String department) {
    return _firestore
        .collection(_staffCollection)
        .where('department', isEqualTo: department)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => StaffMember.fromJson(doc.data()))
            .toList());
  }

  /// Stream a single staff member by ID (real-time updates)
  static Stream<StaffMember?> streamStaffMemberById(String staffId) {
    return _firestore
        .collection(_staffCollection)
        .doc(staffId)
        .snapshots()
        .map((snapshot) {
      if (snapshot.exists && snapshot.data() != null) {
        return StaffMember.fromJson(snapshot.data()!);
      }
      return null;
    });
  }

  // ==================== REPORT MANAGEMENT ====================

  /// Submit a report - stores it in both staff-specific collection and all_reports
  static Future<String> submitReport(IssueReport report) async {
    try {
      print('🔄 Submitting report to staff member: ${report.staffMemberName}');

      // Store in staff-specific collection: staff_reports/{staffId}/reports/{reportId}
      await _firestore
          .collection(_staffReportsCollection)
          .doc(report.staffMemberId)
          .collection('reports')
          .doc(report.id)
          .set(report.toJson());

      print('✅ Report stored in staff-specific collection');

      // Also store in central all_reports collection for admin/tracking
      await _firestore
          .collection(_allReportsCollection)
          .doc(report.id)
          .set(report.toJson());

      print('✅ Report stored in central collection');
      print('✅ Report submitted successfully!');

      return report.id;
    } catch (e) {
      print('❌ Error submitting report: $e');
      throw Exception('Error submitting report: $e');
    }
  }

  /// Get all reports for a specific staff member
  static Future<List<IssueReport>> getReportsForStaff(String staffId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_staffReportsCollection)
          .doc(staffId)
          .collection('reports')
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map(
              (doc) => IssueReport.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('❌ Error fetching reports for staff: $e');
      throw Exception('Error fetching reports for staff: $e');
    }
  }

  /// Get reports submitted by a specific student
  static Future<List<IssueReport>> getReportsByStudent(String studentId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_allReportsCollection)
          .where('studentId', isEqualTo: studentId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map(
              (doc) => IssueReport.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('❌ Error fetching student reports: $e');
      throw Exception('Error fetching student reports: $e');
    }
  }

  /// Stream reports for a student (real-time updates)
  static Stream<List<IssueReport>> streamReportsByStudent(String studentId) {
    return _firestore
        .collection(_allReportsCollection)
        .where('studentId', isEqualTo: studentId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => IssueReport.fromJson(doc.data()))
            .toList());
  }

  /// Get all reports (admin view)
  static Future<List<IssueReport>> getAllReports() async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_allReportsCollection)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map(
              (doc) => IssueReport.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('❌ Error fetching all reports: $e');
      throw Exception('Error fetching all reports: $e');
    }
  }

  /// Update report status
  static Future<void> updateReportStatus(
      String reportId, String staffId, String newStatus) async {
    try {
      final updateData = {
        'status': newStatus,
        'updatedAt': DateTime.now().toIso8601String(),
      };

      // Update in staff-specific collection
      await _firestore
          .collection(_staffReportsCollection)
          .doc(staffId)
          .collection('reports')
          .doc(reportId)
          .update(updateData);

      // Update in central collection
      await _firestore
          .collection(_allReportsCollection)
          .doc(reportId)
          .update(updateData);

      print('✅ Report status updated to: $newStatus');

      // Get report details to send notification
      try {
        final reportDoc = await _firestore
            .collection(_allReportsCollection)
            .doc(reportId)
            .get();

        if (reportDoc.exists) {
          final reportData = reportDoc.data();
          if (reportData != null) {
            final studentId = reportData['studentId'] as String?;
            final reportTitle = reportData['title'] as String?;

            if (studentId != null && reportTitle != null) {
              // Get student's user ID from users collection
              final studentQuery = await _firestore
                  .collection(_usersCollection)
                  .where('studentId', isEqualTo: studentId)
                  .limit(1)
                  .get();

              if (studentQuery.docs.isNotEmpty) {
                final userId = studentQuery.docs.first.id;

                // Send notification to student
                await NotificationService.sendStatusUpdateNotification(
                  userId: userId,
                  reportTitle: reportTitle,
                  newStatus: newStatus,
                  reportId: reportId,
                );
                print('✅ Notification sent to student');
              }
            }
          }
        }
      } catch (e) {
        print('⚠️ Non-critical: Failed to send notification: $e');
        // Don't throw error - notification failure shouldn't stop status update
      }
    } catch (e) {
      print('❌ Error updating report status: $e');
      throw Exception('Error updating report status: $e');
    }
  }

  /// Get report by ID
  static Future<IssueReport?> getReportById(String reportId) async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection(_allReportsCollection)
          .doc(reportId)
          .get();

      if (doc.exists && doc.data() != null) {
        return IssueReport.fromJson(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print('❌ Error fetching report: $e');
      throw Exception('Error fetching report: $e');
    }
  }

  /// Delete a report
  static Future<void> deleteReport(String reportId, String staffId) async {
    try {
      // Delete from staff-specific collection
      await _firestore
          .collection(_staffReportsCollection)
          .doc(staffId)
          .collection('reports')
          .doc(reportId)
          .delete();

      // Delete from central collection
      await _firestore.collection(_allReportsCollection).doc(reportId).delete();

      print('✅ Report deleted successfully');
    } catch (e) {
      print('❌ Error deleting report: $e');
      throw Exception('Error deleting report: $e');
    }
  }

  /// Get reports count for a staff member
  static Future<int> getReportsCountForStaff(String staffId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_staffReportsCollection)
          .doc(staffId)
          .collection('reports')
          .get();

      return snapshot.docs.length;
    } catch (e) {
      print('❌ Error getting reports count: $e');
      return 0;
    }
  }

  /// Get reports by status for a staff member
  static Future<List<IssueReport>> getReportsByStatus(
      String staffId, String status) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_staffReportsCollection)
          .doc(staffId)
          .collection('reports')
          .where('status', isEqualTo: status)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map(
              (doc) => IssueReport.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('❌ Error fetching reports by status: $e');
      throw Exception('Error fetching reports by status: $e');
    }
  }

  /// Stream reports for a staff member (real-time updates)
  static Stream<List<IssueReport>> streamReportsForStaff(String staffId) {
    return _firestore
        .collection(_staffReportsCollection)
        .doc(staffId)
        .collection('reports')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => IssueReport.fromJson(doc.data()))
            .toList());
  }

  /// Stream all reports (real-time updates)
  static Stream<List<IssueReport>> streamAllReports() {
    return _firestore
        .collection(_allReportsCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => IssueReport.fromJson(doc.data()))
            .toList());
  }
}
