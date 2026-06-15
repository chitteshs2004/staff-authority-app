import '../services/firebase_service.dart';
import '../data/sample_data.dart';

/// Utility class to initialize Firestore with initial data
class InitializeFirestore {
  /// Initialize all staff members in Firestore
  /// This should be run once when setting up the app
  static Future<void> initializeStaffMembers() async {
    try {
      print('=== INITIALIZING FIRESTORE DATA ===');

      await FirebaseService.initializeStaffMembers(
        SampleData.staffMembers,
      );

      print('=== FIRESTORE INITIALIZATION COMPLETE ===');
    } catch (e) {
      print('❌ Error during Firestore initialization: $e');
      rethrow;
    }
  }

  /// Check if staff members are already initialized
  static Future<bool> isStaffInitialized() async {
    try {
      final staffMembers = await FirebaseService.getAllStaffMembers();
      return staffMembers.isNotEmpty;
    } catch (e) {
      print('❌ Error checking staff initialization: $e');
      return false;
    }
  }

  /// Initialize staff if not already done
  static Future<void> initializeIfNeeded() async {
    try {
      final isInitialized = await isStaffInitialized();

      if (!isInitialized) {
        print('📦 Staff members not found in Firestore. Initializing...');
        await initializeStaffMembers();
      } else {
        print('✅ Staff members already initialized in Firestore');
      }
    } catch (e) {
      print('❌ Error during initialization check: $e');
      rethrow;
    }
  }
}
