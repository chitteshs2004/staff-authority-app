import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Background message handler - must be a top-level function
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('📩 Background message received: ${message.messageId}');
  print('Title: ${message.notification?.title}');
  print('Body: ${message.notification?.body}');
}

class NotificationService {
  factory NotificationService() => _instance;
  NotificationService._internal();
  static final NotificationService _instance = NotificationService._internal();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? _fcmToken;
  String? get fcmToken => _fcmToken;

  /// Initialize notification service
  Future<void> initialize() async {
    try {
      print('🔔 Initializing Notification Service...');

      // Request notification permissions
      await _requestPermissions();

      // Configure local notifications
      await _configureLocalNotifications();

      // Configure Firebase Cloud Messaging
      await _configureFCM();

      // Get and store FCM token
      await _getFCMToken();

      // Listen for token refresh
      _listenToTokenRefresh();

      print('✅ Notification Service initialized successfully');
    } catch (e) {
      print('❌ Error initializing notification service: $e');
    }
  }

  /// Request notification permissions from user
  Future<void> _requestPermissions() async {
    try {
      NotificationSettings settings =
          await _firebaseMessaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
        announcement: false,
        carPlay: false,
        criticalAlert: false,
      );

      print(
          '📱 Notification permission status: ${settings.authorizationStatus}');

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        print('✅ User granted notification permissions');
      } else if (settings.authorizationStatus ==
          AuthorizationStatus.provisional) {
        print('⚠️ User granted provisional notification permissions');
      } else {
        print('❌ User declined notification permissions');
      }
    } catch (e) {
      print('❌ Error requesting permissions: $e');
    }
  }

  /// Configure local notifications for foreground messages
  Future<void> _configureLocalNotifications() async {
    try {
      // Android notification channel for high priority notifications
      const AndroidNotificationChannel channel = AndroidNotificationChannel(
        'report_status_updates', // id
        'Report Status Updates', // name
        description: 'Notifications for report status changes', // description
        importance: Importance.high,
        playSound: true,
        enableVibration: true,
        showBadge: true,
      );

      // Create the notification channel on Android
      await _localNotifications
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);

      // Initialize local notifications
      const AndroidInitializationSettings androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const DarwinInitializationSettings iOSSettings =
          DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const InitializationSettings initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iOSSettings,
      );

      await _localNotifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      print('✅ Local notifications configured');
    } catch (e) {
      print('❌ Error configuring local notifications: $e');
    }
  }

  /// Configure Firebase Cloud Messaging
  Future<void> _configureFCM() async {
    try {
      // Set background message handler
      FirebaseMessaging.onBackgroundMessage(
          _firebaseMessagingBackgroundHandler);

      // Handle foreground messages
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

      // Handle notification tap when app is in background
      FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

      // Check if app was opened from terminated state via notification
      RemoteMessage? initialMessage =
          await _firebaseMessaging.getInitialMessage();
      if (initialMessage != null) {
        _handleNotificationTap(initialMessage);
      }

      print('✅ FCM configured');
    } catch (e) {
      print('❌ Error configuring FCM: $e');
    }
  }

  /// Get FCM token and store it in Firestore
  Future<void> _getFCMToken() async {
    try {
      // Get the token
      _fcmToken = await _firebaseMessaging.getToken();
      print('📱 FCM Token: $_fcmToken');

      // Store token in Firestore
      if (_fcmToken != null && _auth.currentUser != null) {
        await _storeFCMToken(_fcmToken!);
      }
    } catch (e) {
      print('❌ Error getting FCM token: $e');
    }
  }

  /// Store FCM token in Firestore user document
  Future<void> _storeFCMToken(String token) async {
    try {
      final userId = _auth.currentUser?.uid;
      if (userId == null) {
        print('⚠️ No user logged in, cannot store FCM token');
        return;
      }

      await _firestore.collection('users').doc(userId).set({
        'fcmToken': token,
        'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      print('✅ FCM token stored in Firestore');
    } catch (e) {
      print('❌ Error storing FCM token: $e');
    }
  }

  /// Listen to token refresh and update in Firestore
  void _listenToTokenRefresh() {
    _firebaseMessaging.onTokenRefresh.listen((newToken) {
      print('🔄 FCM Token refreshed: $newToken');
      _fcmToken = newToken;
      _storeFCMToken(newToken);
    });
  }

  /// Handle foreground messages
  void _handleForegroundMessage(RemoteMessage message) {
    print('📩 Foreground message received: ${message.messageId}');
    print('Title: ${message.notification?.title}');
    print('Body: ${message.notification?.body}');
    print('Data: ${message.data}');

    // Show local notification when app is in foreground
    _showLocalNotification(message);
  }

  /// Show local notification
  Future<void> _showLocalNotification(RemoteMessage message) async {
    try {
      final notification = message.notification;
      if (notification == null) return;

      // Android notification details
      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
        'report_status_updates',
        'Report Status Updates',
        channelDescription: 'Notifications for report status changes',
        importance: Importance.high,
        priority: Priority.high,
        showWhen: true,
        icon: '@mipmap/ic_launcher',
        playSound: true,
        enableVibration: true,
      );

      // iOS notification details
      const DarwinNotificationDetails iOSDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const NotificationDetails notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iOSDetails,
      );

      // Show notification
      await _localNotifications.show(
        notification.hashCode,
        notification.title,
        notification.body,
        notificationDetails,
        payload: message.data.toString(),
      );

      print('✅ Local notification displayed');
    } catch (e) {
      print('❌ Error showing local notification: $e');
    }
  }

  /// Handle notification tap
  void _handleNotificationTap(RemoteMessage message) {
    print('🔔 Notification tapped: ${message.messageId}');
    print('Data: ${message.data}');

    // Navigate to specific screen based on notification data
    // You can extract reportId from message.data and navigate to report details
    final reportId = message.data['reportId'];
    if (reportId != null) {
      print('📄 Navigate to report: $reportId');
      // Navigation logic can be added here when needed
    }
  }

  /// Handle local notification tap
  void _onNotificationTapped(NotificationResponse response) {
    print('🔔 Local notification tapped');
    print('Payload: ${response.payload}');

    // Navigate to specific screen based on payload (can be implemented as needed)
  }

  /// Send notification to a specific user (called from backend/cloud function)
  /// This is a helper method to show the structure, actual sending should be done
  /// from a secure backend or Cloud Function
  static Future<void> sendStatusUpdateNotification({
    required String userId,
    required String reportTitle,
    required String newStatus,
    required String reportId,
  }) async {
    try {
      // Get user's FCM token
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();

      final fcmToken = userDoc.data()?['fcmToken'] as String?;
      if (fcmToken == null) {
        print('⚠️ User has no FCM token');
        return;
      }

      print('📤 Sending notification to user: $userId');
      print('FCM Token: $fcmToken');
      print('Report: $reportTitle');
      print('New Status: $newStatus');

      // Store notification in Firestore for user to see in app
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('notifications')
          .add({
        'title': 'Report Status Updated',
        'body': 'Your report "$reportTitle" status changed to: $newStatus',
        'reportId': reportId,
        'status': newStatus,
        'createdAt': FieldValue.serverTimestamp(),
        'read': false,
      });

      print('✅ Notification data stored in Firestore');

      // Note: Actual FCM message sending should be done from a secure backend
      // or Cloud Function to keep the Server Key secure
      print('⚠️ To send actual push notifications, set up a Cloud Function');
    } catch (e) {
      print('❌ Error sending notification: $e');
    }
  }

  /// Clear all notifications
  Future<void> clearAllNotifications() async {
    await _localNotifications.cancelAll();
    print('🗑️ All notifications cleared');
  }

  /// Clear specific notification by ID
  Future<void> clearNotification(int id) async {
    await _localNotifications.cancel(id);
    print('🗑️ Notification $id cleared');
  }

  /// Get notification count for user
  static Future<int> getUnreadNotificationCount(String userId) async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('notifications')
          .where('read', isEqualTo: false)
          .get();

      return snapshot.docs.length;
    } catch (e) {
      print('❌ Error getting notification count: $e');
      return 0;
    }
  }

  /// Mark notification as read
  static Future<void> markNotificationAsRead(
      String userId, String notificationId) async {
    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('notifications')
          .doc(notificationId)
          .update({'read': true});
    } catch (e) {
      print('❌ Error marking notification as read: $e');
    }
  }

  /// Stream user notifications
  static Stream<QuerySnapshot> streamUserNotifications(String userId) {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('notifications')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }
}
