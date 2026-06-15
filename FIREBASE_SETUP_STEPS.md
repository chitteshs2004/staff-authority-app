# Firebase Setup Steps for Student Issue Reporter

## 🚀 Quick Setup Guide

### 1. Deploy Firestore Rules

Deploy the security rules to your Firebase project:

```bash
firebase deploy --only firestore:rules
```

Or if you haven't initialized Firebase CLI yet:

```bash
# Install Firebase CLI (if not installed)
npm install -g firebase-tools

# Login to Firebase
firebase login

# Initialize Firebase in your project
firebase init firestore

# Deploy rules
firebase deploy --only firestore:rules
```

### 2. Run the App

The app will automatically initialize staff members on first run:

```bash
flutter run
```

### 3. Verify in Firebase Console

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project
3. Navigate to **Firestore Database**
4. You should see these collections:
   - ✅ `users` - Will populate when users sign up
   - ✅ `staff_members` - Populated automatically with 6 staff members
   - ✅ `all_reports` - Will populate when students submit reports
   - ✅ `staff_reports` - Will create subcollections per staff member

### 4. Test the System

1. **Sign up a test student account**
2. **Navigate to "Report an Issue"**
3. **Select a staff member**
4. **Fill out the report form**
5. **Submit the report**
6. **Check Firebase Console** to see:
   - Report in `all_reports/{reportId}`
   - Report in `staff_reports/{staffId}/reports/{reportId}`

## 📊 Firestore Structure (After Setup)

```
📦 Firestore Database
├── 📁 users
│   └── {userId}
│       ├── uid
│       ├── email
│       ├── fullName
│       ├── studentId
│       └── department
│
├── 📁 staff_members
│   ├── 5 (Dr. A. Tamilarasi)
│   ├── 6 (Dr. M. Pyingkodi)
│   ├── 7 (Dr. P. Vijayakumar)
│   ├── 10 (Dr. S. Hemalatha)
│   ├── 11 (Dr. L. Rahunathan)
│   └── 12 (Dr. M. Jagadeesan)
│
├── 📁 all_reports
│   └── {reportId}
│       ├── id
│       ├── studentName
│       ├── staffMemberId
│       ├── title
│       ├── description
│       └── status
│
└── 📁 staff_reports
    ├── 5
    │   └── 📁 reports
    │       └── {reportId}
    ├── 6
    │   └── 📁 reports
    │       └── {reportId}
    └── ...
```

## 🔍 Monitoring Reports

### View All Reports for a Specific Staff

In Firebase Console:
1. Go to **Firestore Database**
2. Navigate to: `staff_reports` → `{staffId}` → `reports`
3. You'll see all reports for that staff member

### View All Reports (Admin View)

In Firebase Console:
1. Go to **Firestore Database**
2. Navigate to: `all_reports`
3. You'll see all reports from all students to all staff

## 🛠️ Manual Operations

### Manually Add a Staff Member

```dart
final newStaff = StaffMember(
  id: '13',
  name: 'Dr. New Professor',
  department: 'MCA',
  position: 'Professor',
  email: 'professor@kongu.ac.in',
  phone: '9876543210',
  avatar: 'assets/images/logos/default_logo.jpg',
);

await FirebaseService.initializeStaffMembers([newStaff]);
```

### Query Reports in Your App

```dart
// Get reports for specific staff
final reports = await FirebaseService.getReportsForStaff('5');

// Get reports by a student
final myReports = await FirebaseService.getReportsByStudent('STUDENT123');

// Get pending reports for staff
final pending = await FirebaseService.getReportsByStatus('5', 'Pending');
```

## 🔐 Security Rules Explanation

### Current Rules (Development-Friendly)
- ✅ Any authenticated user can read/write
- ⚠️ Suitable for development and testing
- ⚠️ Should be tightened for production

### Recommended Production Rules

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Users can only access their own data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Anyone authenticated can read staff
    match /staff_members/{staffId} {
      allow read: if request.auth != null;
      allow write: if false; // Only admins via Firebase Console
    }
    
    // Students can read their own reports, create new ones
    match /all_reports/{reportId} {
      allow read: if request.auth != null && 
                    (resource.data.studentEmail == request.auth.token.email);
      allow create: if request.auth != null;
      allow update, delete: if false; // Only admins
    }
    
    // Staff can access their reports
    match /staff_reports/{staffId}/reports/{reportId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null;
      allow update: if request.auth != null && 
                      (resource.data.staffMemberEmail == request.auth.token.email);
      allow delete: if false; // Only admins
    }
  }
}
```

## 📱 Testing Checklist

- [ ] Staff members initialized in Firestore
- [ ] User can sign up and create account
- [ ] User can sign in with credentials
- [ ] Staff selection screen shows all 6 staff members
- [ ] Report form can be filled out
- [ ] Report submission creates entries in both collections
- [ ] Reports appear in Firebase Console
- [ ] Real-time updates work (if implemented)
- [ ] Report status can be updated
- [ ] Security rules are deployed

## 🆘 Troubleshooting

### Issue: Staff members not showing
**Solution:** Check Firebase Console → Firestore Database → staff_members collection
- If empty, restart the app to trigger initialization
- Check console logs for initialization errors

### Issue: Permission denied when submitting report
**Solution:** 
1. Check Firebase Console → Firestore Database → Rules
2. Ensure rules match those in `firestore.rules`
3. Deploy rules: `firebase deploy --only firestore:rules`

### Issue: Reports not appearing
**Solution:**
1. Check Firebase Console → Firestore Database
2. Look in both `all_reports` and `staff_reports/{staffId}/reports`
3. Check console logs for submission errors

### Issue: Firestore initialization failed
**Solution:**
1. Ensure Firebase is properly initialized in `main.dart`
2. Check `google-services.json` (Android) is present
3. Verify internet connection
4. Check Firebase Console for project status

## 📚 Additional Resources

- [Firebase Configuration Guide](./FIREBASE_CONFIGURATION.md) - Detailed structure explanation
- [Firestore Documentation](https://firebase.google.com/docs/firestore)
- [Firebase Security Rules](https://firebase.google.com/docs/firestore/security/get-started)
- [Flutter Firebase Setup](https://firebase.google.com/docs/flutter/setup)

## ✅ Success Criteria

Your Firebase setup is complete when:
1. ✅ App starts without errors
2. ✅ 6 staff members visible in Firestore
3. ✅ Users can sign up and sign in
4. ✅ Reports can be submitted
5. ✅ Reports appear in correct collections
6. ✅ No permission errors in console

