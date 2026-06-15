# 📱 Push Notifications - Quick Start

**Quick guide to get push notifications working in 5 minutes!**

## ⚡ Quick Setup

### 1. Install Flutter Dependencies
```bash
flutter pub get
```

### 2. Install and Deploy Cloud Functions
```bash
# Install Node.js dependencies
cd functions
npm install

# Deploy to Firebase
firebase deploy --only functions
```

### 3. Build and Run the App
```bash
cd ..
flutter run
```

## ✅ That's It!

The app now supports push notifications. Here's what happens automatically:

1. **On login**: FCM token is generated and stored
2. **On status change**: Cloud Function detects and sends notification
3. **On device**: Notification appears in notification bar

## 🧪 Quick Test

1. Open the app and log in
2. Check logs for: `FCM Token: [your-token]` and `Notification service initialized`
3. From admin/staff panel, change a report status
4. Notification should appear on the student's device!

## 📊 Verify Setup

### Check FCM Token
1. Open Firebase Console → Firestore
2. Navigate to `users/{userId}`
3. Check for `fcmToken` field

### Check Cloud Functions
```bash
firebase functions:list
```
Should show:
- ✅ `notifyReportStatusChange`
- ✅ `notifyReportStatusChangeStaff`
- ✅ `sendCustomNotification`
- ✅ `cleanupOldNotifications`

### View Logs
```bash
# Flutter logs
flutter logs

# Cloud Function logs
firebase functions:log
```

## 🎯 How to Use

### Automatic Notifications
Status changes automatically trigger notifications - no code needed!

### Manual Notifications (Optional)
```dart
await NotificationService.sendStatusUpdateNotification(
  userId: 'user123',
  reportTitle: 'Lab Equipment Issue',
  newStatus: 'Resolved',
  reportId: 'report456',
);
```

### Get Notification Count
```dart
final count = await NotificationService.getUnreadNotificationCount(userId);
```

### Stream Notifications
```dart
NotificationService.streamUserNotifications(userId).listen((snapshot) {
  print('New notifications: ${snapshot.docs.length}');
});
```

## 🔧 Troubleshooting

**No notifications?**
- ✅ Check device notification permissions
- ✅ Ensure Cloud Functions are deployed: `firebase functions:list`
- ✅ Check logs: `firebase functions:log`
- ✅ Verify FCM token in Firestore

**Still not working?**
See detailed troubleshooting in `PUSH_NOTIFICATIONS_SETUP.md`

## 📚 More Info

For detailed documentation, see:
- `PUSH_NOTIFICATIONS_SETUP.md` - Complete setup guide
- `functions/README.md` - Cloud Functions documentation

---

**🎉 Done!** Your app now sends push notifications when report status changes.

