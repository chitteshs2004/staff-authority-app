# 📱 Push Notifications Setup Guide

This guide explains how to set up and use push notifications for report status changes in the Student Issue Reporter app.

## ✅ What's Implemented

The app now supports **push notifications** that automatically notify students when their report status changes. Notifications appear in the device notification bar even when the app is closed.

### Features
- ✅ **Real-time notifications** when report status changes
- ✅ **Foreground & background support** - works when app is open, minimized, or closed
- ✅ **Android notification channel** with high priority
- ✅ **FCM token management** - automatic token storage and refresh
- ✅ **Notification history** - stored in Firestore for in-app viewing
- ✅ **Cloud Functions** - automatic notification sending on status change
- ✅ **Error handling** - invalid tokens are automatically removed

## 📋 Prerequisites

1. **Firebase Project** with Cloud Messaging enabled
2. **Node.js** version 18 or higher installed
3. **Firebase CLI** installed: `npm install -g firebase-tools`

## 🚀 Setup Instructions

### Step 1: Install Dependencies

The required packages have already been added to `pubspec.yaml`:
- `firebase_messaging: ^15.1.6`
- `flutter_local_notifications: ^18.0.1`

Run:
```bash
flutter pub get
```

### Step 2: Initialize Cloud Functions

Navigate to the project root and initialize Firebase Functions:

```bash
# Login to Firebase (if not already logged in)
firebase login

# Initialize Functions
cd functions
npm install
```

### Step 3: Deploy Cloud Functions

Deploy the notification functions to Firebase:

```bash
# From project root
firebase deploy --only functions
```

This will deploy the following functions:
- `notifyReportStatusChange` - Triggers when report status changes in `all_reports` collection
- `notifyReportStatusChangeStaff` - Backup trigger for staff-specific collection
- `sendCustomNotification` - Callable function for custom notifications
- `cleanupOldNotifications` - Scheduled function to clean up old notifications (runs daily)

### Step 4: Configure Android

The Android manifest has been updated with:
- ✅ Notification permissions (`POST_NOTIFICATIONS`)
- ✅ Internet permission
- ✅ Vibrate permission
- ✅ Boot completed permission
- ✅ Firebase Cloud Messaging service
- ✅ Default notification channel configuration

### Step 5: Build and Run

```bash
flutter clean
flutter pub get
flutter run
```

## 🔔 How It Works

### Notification Flow

1. **User logs in** → FCM token is generated and stored in Firestore
2. **Staff updates report status** → Firestore `all_reports` document is updated
3. **Cloud Function triggers** → Detects status change
4. **Function retrieves FCM token** → Gets student's device token from Firestore
5. **Notification sent** → FCM sends push notification to student's device
6. **Notification stored** → Copy saved in `users/{userId}/notifications` collection
7. **User receives notification** → Shows in notification bar with title, body, and sound

### Token Management

- **Initial token**: Generated on first app launch
- **Token storage**: Saved in `users/{userId}` document as `fcmToken` field
- **Token refresh**: Automatically updated when FCM refreshes the token
- **Invalid tokens**: Removed from Firestore if FCM reports them as invalid

## 📁 File Structure

```
lib/
├── services/
│   ├── notification_service.dart    # Handles FCM setup and local notifications
│   └── firebase_service.dart        # Updated to trigger notifications
├── main.dart                        # Initializes notification service

functions/
├── index.js                         # Cloud Functions for sending notifications
├── package.json                     # Node.js dependencies
└── .gitignore                       # Git ignore rules

android/
└── app/
    └── src/
        └── main/
            └── AndroidManifest.xml  # Android permissions and FCM config
```

## 🧪 Testing Notifications

### Test 1: Foreground Notification
1. Open the app on your device
2. Go to another device/admin panel
3. Update a report status for the logged-in user
4. **Expected**: Notification appears even though app is open

### Test 2: Background Notification
1. Open the app and minimize it (press home button)
2. Update a report status
3. **Expected**: Notification appears in notification bar
4. Tap notification → App opens to reports screen

### Test 3: Terminated State
1. Force close the app completely
2. Update a report status
3. **Expected**: Notification appears in notification bar
4. Tap notification → App launches

### Manual Testing via Firebase Console

1. Go to Firebase Console → Cloud Messaging
2. Click "Send test message"
3. Add your FCM token (check logs when app starts)
4. Send the test notification

### Check Logs

Monitor Cloud Function logs:
```bash
firebase functions:log
```

Check Flutter logs:
```bash
flutter logs
```

Look for:
- ✅ `Notification service initialized`
- ✅ `FCM Token: [your-token]`
- ✅ `FCM token stored in Firestore`
- ✅ `Report status updated to: [status]`
- ✅ `Notification sent to student`

## 🎨 Customizing Notifications

### Change Notification Sound

Edit `lib/services/notification_service.dart`:
```dart
const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
  'report_status_updates',
  'Report Status Updates',
  // ... other settings ...
  sound: RawResourceAndroidNotificationSound('your_sound_file'), // Add custom sound
);
```

### Change Notification Icon

1. Add your icon to `android/app/src/main/res/drawable/`
2. Update `AndroidManifest.xml`:
```xml
<meta-data
    android:name="com.google.firebase.messaging.default_notification_icon"
    android:resource="@drawable/your_icon" />
```

### Change Notification Channel

Edit `lib/services/notification_service.dart`:
```dart
const AndroidNotificationChannel channel = AndroidNotificationChannel(
  'your_channel_id',
  'Your Channel Name',
  description: 'Your channel description',
  importance: Importance.high,
);
```

## 🔧 Troubleshooting

### Notifications not appearing?

1. **Check permissions**: 
   - Go to device Settings → Apps → Your App → Notifications
   - Ensure notifications are enabled

2. **Check FCM token**:
   - Look for "FCM Token" in logs when app starts
   - Verify token is stored in Firestore `users/{userId}` document

3. **Check Cloud Functions**:
   ```bash
   firebase functions:log
   ```
   - Look for errors in function execution
   - Ensure functions are deployed: `firebase functions:list`

4. **Check Firestore rules**:
   - Ensure users can write their FCM token
   - Ensure functions can read user data

5. **Rebuild app**:
   ```bash
   flutter clean
   flutter pub get
   flutter run
   ```

### Cloud Functions not triggering?

1. **Check deployment**:
   ```bash
   firebase deploy --only functions
   ```

2. **Check Firestore structure**:
   - Ensure reports are in `all_reports` collection
   - Ensure status field changes trigger the function

3. **Check function logs**:
   ```bash
   firebase functions:log --only notifyReportStatusChange
   ```

### Invalid token errors?

- Tokens are automatically removed if invalid
- User needs to log in again to generate a new token
- Check for errors in logs

## 📊 Monitoring

### Firebase Console

1. **Cloud Messaging**: Monitor sent notifications
2. **Functions**: View function execution logs and errors
3. **Firestore**: Check stored notifications in `users/{userId}/notifications`

### In-App Monitoring

Access notification count:
```dart
final count = await NotificationService.getUnreadNotificationCount(userId);
```

Stream notifications:
```dart
NotificationService.streamUserNotifications(userId).listen((snapshot) {
  final notifications = snapshot.docs;
  // Display in UI
});
```

## 💰 Cost Considerations

- **FCM**: Free for unlimited notifications
- **Cloud Functions**: 
  - Free tier: 2M invocations/month
  - After free tier: $0.40 per million invocations
- **Firestore**: 
  - Free tier: 50K reads, 20K writes per day
  - Check your Firebase pricing plan

## 🔒 Security

- ✅ FCM tokens are stored securely in Firestore
- ✅ Only authenticated users can receive notifications
- ✅ Cloud Functions validate data before sending
- ✅ Invalid tokens are automatically cleaned up
- ✅ Notifications include only necessary data

## 🎯 Next Steps

1. **Create Notification Screen**: Display notification history in the app
2. **Add notification badges**: Show unread count on UI
3. **Add notification preferences**: Let users choose which notifications to receive
4. **Add notification actions**: Quick actions from notification (e.g., "View Report")
5. **Add rich notifications**: Include images or action buttons

## 📚 Additional Resources

- [Firebase Cloud Messaging](https://firebase.google.com/docs/cloud-messaging)
- [Flutter Local Notifications](https://pub.dev/packages/flutter_local_notifications)
- [Firebase Cloud Functions](https://firebase.google.com/docs/functions)
- [Android Notification Channels](https://developer.android.com/training/notify-user/channels)

## ✅ Verification Checklist

- [ ] Dependencies installed (`flutter pub get`)
- [ ] Cloud Functions deployed (`firebase deploy --only functions`)
- [ ] App builds successfully
- [ ] FCM token appears in Firestore after login
- [ ] Notifications appear when report status changes
- [ ] Notifications work in foreground, background, and terminated states
- [ ] Tapping notification opens the app
- [ ] Cloud Function logs show successful execution
- [ ] No errors in Flutter logs

---

**🎉 Congratulations!** Your app now supports push notifications for report status changes!

For issues or questions, check the troubleshooting section or review the Cloud Function logs.

