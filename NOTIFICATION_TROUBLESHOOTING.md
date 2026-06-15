# 🔧 Push Notifications Troubleshooting Guide

## ❗ You're Not Getting Notifications? Here's Why

If the status changes in your app but you don't get notifications, it's because **the notification system requires Cloud Functions to be deployed**. The status update you see is coming from Firestore real-time updates, NOT from a push notification.

## 📊 How It Actually Works

```
STUDENT APP                    FIRESTORE                   CLOUD FUNCTION                  NOTIFICATION
   │                              │                            │                               │
   │  1. Login                    │                            │                               │
   │──────────────────────────►   │                            │                               │
   │  2. FCM Token stored         │                            │                               │
   │                              │                            │                               │
   │                              │  3. Staff changes status  │                               │
   │                              │  (from web dashboard)      │                               │
   │                              │◄───────────────────────────│                               │
   │                              │                            │                               │
   │  4. Real-time update         │  5. Cloud Function         │                               │
   │  (Status changes in UI)      │  detects change            │                               │
   │◄──────────────────────────── │───────────────────────────►│                               │
   │                              │                            │                               │
   │                              │                            │  6. Sends notification        │
   │                              │                            │───────────────────────────────►│
   │                              │                            │                               │
   │  7. Notification appears in notification bar              │                               │
   │◄───────────────────────────────────────────────────────────────────────────────────────────│
```

## 🔴 CRITICAL: Status Update ≠ Push Notification

**What you're seeing now:**
- ✅ Status changes in the "My Reports" screen (via Firestore real-time updates)
- ❌ NO notification in the notification bar

**What you should see after setup:**
- ✅ Status changes in the "My Reports" screen (Firestore real-time)
- ✅ Notification appears in the device notification bar 📱
- ✅ Sound + vibration alert
- ✅ Notification stored in Firestore for history

## ⚙️ Why You're Not Getting Notifications

### Issue #1: Cloud Functions Not Deployed ⚠️

**The Problem:**
You haven't deployed the Cloud Functions that send notifications. Without them, status changes happen silently.

**The Solution:**
```bash
# Navigate to functions directory
cd "c:\Users\DINESH\AndroidStudioProjects\mini project\functions"

# Install dependencies
npm install

# Login to Firebase
firebase login

# Deploy Cloud Functions
firebase deploy --only functions
```

**What this does:**
- Deploys 4 Cloud Functions to Firebase
- Functions listen for status changes in Firestore
- When status changes, they automatically send push notifications

**How to verify deployment:**
```bash
firebase functions:list
```

You should see:
- ✅ `notifyReportStatusChange`
- ✅ `notifyReportStatusChangeStaff`
- ✅ `sendCustomNotification`
- ✅ `cleanupOldNotifications`

### Issue #2: FCM Token Not Stored

**Check in the app:**
1. Open the app
2. Tap "Notifications" card on home screen
3. Check if "FCM Token Generated" shows ✅
4. Check if "Token in Firestore" shows ✅

**If token is missing:**
- Logout and login again
- Check Firebase Console → Firestore → `users/{yourUserId}` → should have `fcmToken` field

### Issue #3: Testing from Wrong Interface

**❌ WRONG:** Changing status in the student's "My Reports" screen
- The "My Reports" screen is READ-ONLY
- Students cannot change status themselves
- It only displays current status from Firestore

**✅ CORRECT:** Changing status from staff/admin interface
- Status must be changed by staff members
- From web dashboard or admin panel
- This triggers the Cloud Function

## 🧪 Step-by-Step Testing Guide

### Step 1: Deploy Cloud Functions (REQUIRED!)
```bash
cd functions
npm install
firebase deploy --only functions
```

Watch the deployment. You should see:
```
✔ functions: Finished running predeploy script.
✔ functions[notifyReportStatusChange]: Successful create operation.
✔ functions[notifyReportStatusChangeStaff]: Successful create operation.
✔ functions[sendCustomNotification]: Successful create operation.
✔ functions[cleanupOldNotifications]: Successful create operation.
```

### Step 2: Verify Token Storage
```bash
# Run the app
flutter run
```

In the app:
1. Go to Home Screen
2. Tap "Notifications" card
3. Verify all checks are ✅:
   - User Logged In ✅
   - FCM Token Generated ✅
   - Token in Firestore ✅
4. Copy your FCM token (tap copy icon)

### Step 3: Test from Firebase Console
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project
3. Go to Cloud Messaging
4. Click "Send test message"
5. Paste your FCM token
6. Add title: "Test Notification"
7. Add body: "This is a test"
8. Click "Test"

**Expected result:**
- 📱 Notification appears on your device
- 🔊 Sound plays
- 📳 Device vibrates

If this works, your setup is correct!

### Step 4: Test Status Change
You need to change the status from Firestore directly or from a staff interface:

**Option A: Firebase Console (Manual Test)**
1. Go to Firebase Console → Firestore
2. Navigate to `all_reports` collection
3. Find one of your reports
4. Edit the `status` field
5. Change from "Pending" to "In Progress"
6. Save

**Option B: Staff Web Dashboard**
- Have a staff member log in to the web dashboard
- They change the report status
- Student receives notification

**Expected result:**
- 📱 Notification appears: "Your report '[title]' status changed to: In Progress"
- Status updates in "My Reports" screen
- Notification stored in Firestore

## 🔍 Debug with Built-in Tool

Use the **Notification Debug Screen** in the app:

1. Open the app
2. Tap "Notifications" on home screen
3. View diagnostic results:
   - ✅ Green = All good
   - ⚠️ Orange = Issues found
4. Check FCM token
5. View recent notifications
6. Copy token for testing

## 📋 Common Issues & Fixes

### Issue: "Cloud Functions not deployed"

**Symptoms:**
- Status changes in app
- No notification appears
- No errors in app logs

**Fix:**
```bash
cd functions
npm install
firebase deploy --only functions
```

### Issue: "No FCM Token"

**Symptoms:**
- Debug screen shows "FCM Token: Not generated"
- Token not in Firestore

**Fix:**
```bash
# Logout and login again
# Or reinstall the app
flutter clean
flutter run
```

### Issue: "Token in app but not in Firestore"

**Symptoms:**
- Debug screen shows token exists
- But "Token in Firestore" is ❌

**Fix:**
Check Firestore security rules allow writes:
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

### Issue: "Notification not appearing"

**Symptoms:**
- Cloud Functions deployed
- Token exists
- Status changes
- But no notification

**Check:**
1. Device notification permissions:
   - Settings → Apps → Your App → Notifications → ON
2. Cloud Function logs:
   ```bash
   firebase functions:log
   ```
3. Look for errors like:
   - "Invalid registration token"
   - "User has no FCM token"
   - "Notification sending failed"

### Issue: "Functions executing but notification not sent"

**Check Cloud Function Logs:**
```bash
firebase functions:log --only notifyReportStatusChange
```

Look for:
- ✅ "Report [id] status changed from [old] to [new]"
- ✅ "Sending notification to user: [userId]"
- ✅ "Successfully sent notification: [messageId]"
- ❌ "User has no FCM token"
- ❌ "Invalid registration token"

## 🎯 Quick Checklist

Before reporting an issue, verify:

- [ ] Cloud Functions are deployed (`firebase functions:list`)
- [ ] App is running and user is logged in
- [ ] FCM token is generated (check Debug screen)
- [ ] Token is stored in Firestore (check Debug screen)
- [ ] Device notifications are enabled (Settings → App → Notifications)
- [ ] Status is being changed from external source (not from student app)
- [ ] Cloud Function logs show no errors (`firebase functions:log`)
- [ ] Tested with Firebase Console test message (works = setup correct)

## 📞 Still Not Working?

### View Logs

**Flutter App Logs:**
```bash
flutter logs
```
Look for:
- "✅ Notification service initialized"
- "📱 FCM Token: [token]"
- "✅ FCM token stored in Firestore"
- "📩 Foreground message received"

**Cloud Function Logs:**
```bash
firebase functions:log
```
Look for:
- "Report [id] status changed"
- "Sending notification to user"
- "Successfully sent notification"
- Any error messages

### Test Notification Manually

Use Firebase Console:
1. Cloud Messaging → Send test message
2. Paste your FCM token (from Debug screen)
3. Send test notification

**If this works:** Your setup is correct, issue is with status updates
**If this fails:** FCM token or device setup issue

## 💡 Understanding the Flow

1. **Student opens app → FCM token generated and stored**
   - Token saved in Firestore `users/{userId}/fcmToken`
   - Happens automatically on login

2. **Staff changes report status → Firestore updated**
   - Status field changes in `all_reports/{reportId}`
   - Cloud Function detects this change

3. **Cloud Function triggers → Notification sent**
   - Function reads student's FCM token
   - Sends notification via Firebase Cloud Messaging
   - Stores copy in `users/{userId}/notifications`

4. **Device receives notification → Shows in notification bar**
   - Notification appears even if app is closed
   - Sound + vibration alert
   - Tap opens the app

## 🚀 Next Steps

1. **Deploy Cloud Functions** (if not done):
   ```bash
   cd functions
   npm install
   firebase deploy --only functions
   ```

2. **Verify Setup** using Debug screen in app

3. **Test manually** with Firebase Console test message

4. **Test real scenario** by changing report status from Firebase Console

5. **Monitor logs** to see what's happening:
   ```bash
   firebase functions:log --tail
   ```

## 📚 Additional Resources

- `NOTIFICATION_QUICK_START.md` - 5-minute setup guide
- `PUSH_NOTIFICATIONS_SETUP.md` - Complete setup documentation
- `functions/README.md` - Cloud Functions documentation
- `NOTIFICATION_IMPLEMENTATION_SUMMARY.md` - Overview

---

**Remember:** The notification system requires Cloud Functions to be deployed. Without them, you'll only see real-time UI updates but no actual push notifications! 🎯

