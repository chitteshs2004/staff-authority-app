import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/notification_service.dart';
import '../services/firebase_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationDebugScreen extends StatefulWidget {
  const NotificationDebugScreen({super.key});

  @override
  State<NotificationDebugScreen> createState() =>
      _NotificationDebugScreenState();
}

class _NotificationDebugScreenState extends State<NotificationDebugScreen> {
  String? _fcmToken;
  bool _isLoading = true;
  Map<String, dynamic> _diagnostics = {};

  @override
  void initState() {
    super.initState();
    _runDiagnostics();
  }

  Future<void> _runDiagnostics() async {
    setState(() => _isLoading = true);

    try {
      final user = FirebaseService.currentUser;
      final diagnostics = <String, dynamic>{};

      // Check 1: User logged in?
      diagnostics['userLoggedIn'] = user != null;
      diagnostics['userId'] = user?.uid ?? 'Not logged in';
      diagnostics['userEmail'] = user?.email ?? 'N/A';

      if (user != null) {
        // Check 2: FCM Token exists?
        final notificationService = NotificationService();
        _fcmToken = notificationService.fcmToken;
        diagnostics['fcmTokenExists'] = _fcmToken != null;
        diagnostics['fcmToken'] = _fcmToken ?? 'Not generated';

        // Check 3: Token stored in Firestore?
        final userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

        if (userDoc.exists) {
          final storedToken = userDoc.data()?['fcmToken'];
          diagnostics['tokenInFirestore'] = storedToken != null;
          diagnostics['storedToken'] = storedToken ?? 'Not stored';
          diagnostics['tokenMatch'] = _fcmToken == storedToken;
        } else {
          diagnostics['tokenInFirestore'] = false;
          diagnostics['userDocExists'] = false;
        }

        // Check 4: Notification count
        final notificationCount =
            await NotificationService.getUnreadNotificationCount(user.uid);
        diagnostics['unreadNotifications'] = notificationCount;

        // Check 5: Recent notifications
        final notificationsSnapshot = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('notifications')
            .orderBy('createdAt', descending: true)
            .limit(5)
            .get();

        diagnostics['recentNotifications'] = notificationsSnapshot.docs.length;
        diagnostics['notifications'] = notificationsSnapshot.docs
            .map((doc) => {
                  'title': doc.data()['title'],
                  'body': doc.data()['body'],
                  'status': doc.data()['status'],
                  'read': doc.data()['read'],
                })
            .toList();
      }

      setState(() {
        _diagnostics = diagnostics;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _diagnostics['error'] = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notification Diagnostics'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _runDiagnostics,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildStatusCard(),
                const SizedBox(height: 16),
                _buildDetailsCard(),
                const SizedBox(height: 16),
                _buildInstructionsCard(),
                const SizedBox(height: 16),
                _buildTestButton(),
              ],
            ),
    );
  }

  Widget _buildStatusCard() {
    final allGood = _diagnostics['userLoggedIn'] == true &&
        _diagnostics['fcmTokenExists'] == true &&
        _diagnostics['tokenInFirestore'] == true;

    return Card(
      color: allGood ? Colors.green[50] : Colors.orange[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(
              allGood ? Icons.check_circle : Icons.warning,
              size: 48,
              color: allGood ? Colors.green : Colors.orange,
            ),
            const SizedBox(height: 8),
            Text(
              allGood ? '✅ Notifications Ready' : '⚠️ Setup Incomplete',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: allGood ? Colors.green[900] : Colors.orange[900],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              allGood ? 'All checks passed!' : 'Some issues need attention',
              style: TextStyle(
                color: allGood ? Colors.green[700] : Colors.orange[700],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Diagnostic Details',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            _buildCheckItem(
              '1. User Logged In',
              _diagnostics['userLoggedIn'] == true,
              _diagnostics['userEmail'] ?? 'N/A',
            ),
            _buildCheckItem(
              '2. FCM Token Generated',
              _diagnostics['fcmTokenExists'] == true,
              _diagnostics['fcmTokenExists'] == true ? 'Yes' : 'No',
            ),
            _buildCheckItem(
              '3. Token in Firestore',
              _diagnostics['tokenInFirestore'] == true,
              _diagnostics['tokenInFirestore'] == true ? 'Yes' : 'No',
            ),
            if (_diagnostics['fcmToken'] != null) ...[
              const Divider(height: 32),
              Row(
                children: [
                  const Icon(Icons.key, size: 20),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'FCM Token:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy, size: 20),
                    onPressed: () {
                      if (_fcmToken != null) {
                        Clipboard.setData(ClipboardData(text: _fcmToken!));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('FCM Token copied!'),
                            duration: Duration(seconds: 2),
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _fcmToken ?? 'N/A',
                  style: const TextStyle(
                    fontSize: 10,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
            ],
            const Divider(height: 32),
            Row(
              children: [
                const Icon(Icons.notifications, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Unread Notifications: ${_diagnostics['unreadNotifications'] ?? 0}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            if (_diagnostics['notifications'] != null &&
                (_diagnostics['notifications'] as List).isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text(
                'Recent Notifications:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...(_diagnostics['notifications'] as List).map((notif) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue[200]!),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          notif['title'] ?? 'N/A',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(notif['body'] ?? 'N/A'),
                        Text(
                          'Status: ${notif['status']} • ${notif['read'] ? 'Read' : 'Unread'}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCheckItem(String label, bool passed, String detail) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(
            passed ? Icons.check_circle : Icons.cancel,
            color: passed ? Colors.green : Colors.red,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  detail,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstructionsCard() {
    return Card(
      color: Colors.blue[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.info, color: Colors.blue[900]),
                const SizedBox(width: 8),
                Text(
                  'How Notifications Work',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[900],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInstructionStep(
              '1',
              'Student logs in → FCM token generated',
            ),
            _buildInstructionStep(
              '2',
              'Token stored in Firestore automatically',
            ),
            _buildInstructionStep(
              '3',
              'Staff changes report status (from web dashboard)',
            ),
            _buildInstructionStep(
              '4',
              'Cloud Function detects change',
            ),
            _buildInstructionStep(
              '5',
              'Notification sent to student\'s device',
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange[300]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning, color: Colors.orange[900], size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Note: Cloud Functions must be deployed!',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.orange[900],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInstructionStep(String number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: Colors.blue[900],
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(text),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTestButton() {
    return ElevatedButton.icon(
      onPressed: () {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Test Notification'),
            content: const Text(
              'To test notifications:\n\n'
              '1. Copy your FCM token above\n'
              '2. Go to Firebase Console → Cloud Messaging\n'
              '3. Click "Send test message"\n'
              '4. Paste your FCM token\n'
              '5. Send the message\n\n'
              'Or, have a staff member change a report status from the admin dashboard.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Got it'),
              ),
            ],
          ),
        );
      },
      icon: const Icon(Icons.help),
      label: const Text('How to Test'),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.all(16),
      ),
    );
  }
}
