# Firebase Cloud Functions - Student Issue Reporter

This directory contains Firebase Cloud Functions that handle push notifications for the Student Issue Reporter app.

## Functions

### 1. `notifyReportStatusChange`
- **Trigger**: Firestore document update in `all_reports/{reportId}`
- **Purpose**: Sends push notification when report status changes
- **Behavior**: 
  - Detects status changes
  - Retrieves student's FCM token
  - Sends push notification
  - Stores notification in Firestore

### 2. `notifyReportStatusChangeStaff`
- **Trigger**: Firestore document update in `staff_reports/{staffId}/reports/{reportId}`
- **Purpose**: Backup trigger for staff-specific collection
- **Behavior**: Same as above, but monitors staff collection

### 3. `sendCustomNotification`
- **Type**: HTTPS Callable Function
- **Purpose**: Send custom notifications from app or admin panel
- **Parameters**:
  - `userId`: Target user ID
  - `title`: Notification title
  - `body`: Notification body
  - `data`: Optional data payload
- **Returns**: `{ success: true, messageId: string }`

### 4. `cleanupOldNotifications`
- **Type**: Scheduled Function (runs daily at midnight IST)
- **Purpose**: Clean up notifications older than 30 days
- **Behavior**: 
  - Runs automatically every day
  - Deletes notifications older than 30 days
  - Keeps database clean

## Setup

### Install Dependencies
```bash
cd functions
npm install
```

### Deploy Functions
```bash
# Deploy all functions
firebase deploy --only functions

# Deploy specific function
firebase deploy --only functions:notifyReportStatusChange
```

### Test Locally
```bash
firebase emulators:start --only functions
```

### View Logs
```bash
# View all function logs
firebase functions:log

# View specific function logs
firebase functions:log --only notifyReportStatusChange

# Tail logs (live)
firebase functions:log --only notifyReportStatusChange --tail
```

## Environment

- **Runtime**: Node.js 18
- **Region**: Default (us-central1)
- **Memory**: Default (256MB)
- **Timeout**: Default (60s)

## Dependencies

- `firebase-admin`: Firebase Admin SDK for server-side operations
- `firebase-functions`: Cloud Functions SDK

## Error Handling

Functions include comprehensive error handling:
- ✅ Invalid FCM tokens are automatically removed
- ✅ Missing data is logged but doesn't crash the function
- ✅ All errors are logged to Cloud Functions logs

## Cost

- **Free Tier**: 2M invocations/month, 400,000 GB-seconds, 200,000 GHz-seconds
- **Pricing**: $0.40 per million invocations after free tier

## Security

- Functions run with Firebase Admin privileges
- Callable functions require authentication
- FCM tokens are validated before use
- Sensitive data is never logged

## Monitoring

View function metrics in Firebase Console:
1. Go to Firebase Console
2. Navigate to Functions section
3. View invocation count, execution time, and errors

## Troubleshooting

### Function not triggering?
- Check Firestore structure matches trigger path
- Verify field name is exactly "status"
- Check Cloud Functions logs for errors

### Notification not sending?
- Verify FCM token exists in user document
- Check token is valid (not expired)
- Ensure Cloud Messaging is enabled in Firebase Console

### Invalid token errors?
- Tokens are automatically removed from Firestore
- User needs to log in again to get new token
- Check device has Google Play Services

## Development

To modify functions:
1. Edit `index.js`
2. Test locally: `firebase emulators:start --only functions`
3. Deploy: `firebase deploy --only functions`
4. Monitor: `firebase functions:log`

## Additional Resources

- [Cloud Functions Documentation](https://firebase.google.com/docs/functions)
- [Cloud Messaging Admin API](https://firebase.google.com/docs/cloud-messaging/admin)
- [Firestore Triggers](https://firebase.google.com/docs/functions/firestore-events)

