/**
 * Firebase Cloud Functions for Student Issue Reporter
 * Handles push notifications when report status changes
 */

const functions = require('firebase-functions');
const admin = require('firebase-admin');

// Initialize Firebase Admin
admin.initializeApp();

/**
 * Trigger when a document in all_reports collection is updated
 * Sends push notification to the student when their report status changes
 */
exports.notifyReportStatusChange = functions.firestore
  .document('all_reports/{reportId}')
  .onUpdate(async (change, context) => {
    try {
      const reportId = context.params.reportId;
      const beforeData = change.before.data();
      const afterData = change.after.data();

      // Check if status has changed
      if (beforeData.status === afterData.status) {
        console.log('Status unchanged, no notification needed');
        return null;
      }

      const oldStatus = beforeData.status;
      const newStatus = afterData.status;
      const studentId = afterData.studentId;
      const reportTitle = afterData.title;

      console.log(`Report ${reportId} status changed from ${oldStatus} to ${newStatus}`);
      console.log(`Student ID: ${studentId}`);

      // Get student's user document to retrieve FCM token
      const usersSnapshot = await admin.firestore()
        .collection('users')
        .where('studentId', '==', studentId)
        .limit(1)
        .get();

      if (usersSnapshot.empty) {
        console.log('No user found with studentId:', studentId);
        return null;
      }

      const userDoc = usersSnapshot.docs[0];
      const userId = userDoc.id;
      const userData = userDoc.data();
      const fcmToken = userData.fcmToken;

      if (!fcmToken) {
        console.log('User has no FCM token:', userId);
        return null;
      }

      console.log('Sending notification to user:', userId);

      // Create notification payload
      const payload = {
        notification: {
          title: 'Report Status Updated',
          body: `Your report "${reportTitle}" status changed to: ${newStatus}`,
          sound: 'default',
          badge: '1',
        },
        data: {
          reportId: reportId,
          status: newStatus,
          reportTitle: reportTitle,
          click_action: 'FLUTTER_NOTIFICATION_CLICK',
        },
        android: {
          priority: 'high',
          notification: {
            channelId: 'report_status_updates',
            sound: 'default',
            priority: 'high',
            visibility: 'public',
          },
        },
        apns: {
          payload: {
            aps: {
              sound: 'default',
              badge: 1,
              contentAvailable: true,
            },
          },
        },
      };

      // Send notification via FCM
      try {
        const response = await admin.messaging().send({
          token: fcmToken,
          ...payload,
        });
        console.log('Successfully sent notification:', response);
      } catch (error) {
        console.error('Error sending notification:', error);
        
        // If token is invalid, remove it from user document
        if (error.code === 'messaging/invalid-registration-token' ||
            error.code === 'messaging/registration-token-not-registered') {
          console.log('Removing invalid FCM token');
          await admin.firestore()
            .collection('users')
            .doc(userId)
            .update({
              fcmToken: admin.firestore.FieldValue.delete(),
            });
        }
      }

      // Store notification in user's notifications subcollection
      await admin.firestore()
        .collection('users')
        .doc(userId)
        .collection('notifications')
        .add({
          title: 'Report Status Updated',
          body: `Your report "${reportTitle}" status changed to: ${newStatus}`,
          reportId: reportId,
          status: newStatus,
          oldStatus: oldStatus,
          createdAt: admin.firestore.FieldValue.serverTimestamp(),
          read: false,
        });

      console.log('Notification stored in Firestore');
      return null;

    } catch (error) {
      console.error('Error in notifyReportStatusChange:', error);
      return null;
    }
  });

/**
 * Trigger when a document in staff_reports/{staffId}/reports collection is updated
 * This is a backup trigger in case the all_reports collection is not updated
 */
exports.notifyReportStatusChangeStaff = functions.firestore
  .document('staff_reports/{staffId}/reports/{reportId}')
  .onUpdate(async (change, context) => {
    try {
      const reportId = context.params.reportId;
      const beforeData = change.before.data();
      const afterData = change.after.data();

      // Check if status has changed
      if (beforeData.status === afterData.status) {
        console.log('Status unchanged in staff collection, no notification needed');
        return null;
      }

      const newStatus = afterData.status;
      const studentId = afterData.studentId;
      const reportTitle = afterData.title;

      console.log(`Staff report ${reportId} status changed to ${newStatus}`);

      // Get student's user document to retrieve FCM token
      const usersSnapshot = await admin.firestore()
        .collection('users')
        .where('studentId', '==', studentId)
        .limit(1)
        .get();

      if (usersSnapshot.empty) {
        console.log('No user found with studentId:', studentId);
        return null;
      }

      const userDoc = usersSnapshot.docs[0];
      const userId = userDoc.id;
      const userData = userDoc.data();
      const fcmToken = userData.fcmToken;

      if (!fcmToken) {
        console.log('User has no FCM token:', userId);
        return null;
      }

      console.log('Sending notification to user from staff trigger:', userId);

      // Create notification payload
      const payload = {
        notification: {
          title: 'Report Status Updated',
          body: `Your report "${reportTitle}" status changed to: ${newStatus}`,
          sound: 'default',
        },
        data: {
          reportId: reportId,
          status: newStatus,
          reportTitle: reportTitle,
        },
      };

      // Send notification via FCM
      try {
        await admin.messaging().send({
          token: fcmToken,
          ...payload,
        });
        console.log('Successfully sent notification from staff trigger');
      } catch (error) {
        console.error('Error sending notification:', error);
      }

      return null;
    } catch (error) {
      console.error('Error in notifyReportStatusChangeStaff:', error);
      return null;
    }
  });

/**
 * HTTP Cloud Function to send custom notifications
 * Can be called from the app or admin panel
 */
exports.sendCustomNotification = functions.https.onCall(async (data, context) => {
  try {
    // Verify authentication
    if (!context.auth) {
      throw new functions.https.HttpsError(
        'unauthenticated',
        'User must be authenticated to send notifications'
      );
    }

    const { userId, title, body, data: notificationData } = data;

    if (!userId || !title || !body) {
      throw new functions.https.HttpsError(
        'invalid-argument',
        'Missing required parameters: userId, title, body'
      );
    }

    // Get user's FCM token
    const userDoc = await admin.firestore()
      .collection('users')
      .doc(userId)
      .get();

    if (!userDoc.exists) {
      throw new functions.https.HttpsError(
        'not-found',
        'User not found'
      );
    }

    const fcmToken = userDoc.data().fcmToken;

    if (!fcmToken) {
      throw new functions.https.HttpsError(
        'failed-precondition',
        'User has no FCM token'
      );
    }

    // Send notification
    const response = await admin.messaging().send({
      token: fcmToken,
      notification: {
        title: title,
        body: body,
        sound: 'default',
      },
      data: notificationData || {},
    });

    // Store notification in Firestore
    await admin.firestore()
      .collection('users')
      .doc(userId)
      .collection('notifications')
      .add({
        title: title,
        body: body,
        data: notificationData || {},
        createdAt: admin.firestore.FieldValue.serverTimestamp(),
        read: false,
      });

    return {
      success: true,
      messageId: response,
    };
  } catch (error) {
    console.error('Error in sendCustomNotification:', error);
    throw error;
  }
});

/**
 * Scheduled function to clean up old notifications
 * Runs daily at midnight
 */
exports.cleanupOldNotifications = functions.pubsub
  .schedule('0 0 * * *')
  .timeZone('Asia/Kolkata')
  .onRun(async (context) => {
    try {
      const thirtyDaysAgo = new Date();
      thirtyDaysAgo.setDate(thirtyDaysAgo.getDate() - 30);

      // Get all users
      const usersSnapshot = await admin.firestore()
        .collection('users')
        .get();

      let totalDeleted = 0;

      for (const userDoc of usersSnapshot.docs) {
        const notificationsSnapshot = await admin.firestore()
          .collection('users')
          .doc(userDoc.id)
          .collection('notifications')
          .where('createdAt', '<', thirtyDaysAgo)
          .get();

        const batch = admin.firestore().batch();
        notificationsSnapshot.docs.forEach(doc => {
          batch.delete(doc.ref);
        });

        await batch.commit();
        totalDeleted += notificationsSnapshot.size;
      }

      console.log(`Cleaned up ${totalDeleted} old notifications`);
      return null;
    } catch (error) {
      console.error('Error cleaning up notifications:', error);
      return null;
    }
  });

