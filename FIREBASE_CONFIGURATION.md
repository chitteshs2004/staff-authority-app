# Firebase Configuration for Student Issue Reporter

This document explains the Firebase Firestore structure and how reports are organized for staff members.

## 📋 Table of Contents
- [Firestore Collections Structure](#firestore-collections-structure)
- [Data Models](#data-models)
- [How Reports Work](#how-reports-work)
- [Security Rules](#security-rules)
- [Usage Examples](#usage-examples)
- [Initialization](#initialization)

## 🗂️ Firestore Collections Structure

### 1. **users** Collection
Stores all student/user data.

```
users/{userId}
  ├── uid: string
  ├── email: string
  ├── fullName: string
  ├── studentId: string
  ├── department: string
  ├── photoUrl: string (optional)
  ├── createdAt: string (ISO8601)
  ├── lastLoginAt: string (ISO8601)
  ├── isActive: boolean
  └── signInMethod: string
```

### 2. **staff_members** Collection
Stores all staff member information.

```
staff_members/{staffId}
  ├── id: string
  ├── name: string
  ├── department: string
  ├── position: string
  ├── email: string
  ├── phone: string
  ├── avatar: string
  └── createdAt: string (ISO8601)
```

### 3. **staff_reports** Collection (Staff-Specific Reports)
Each staff member has their own subcollection of reports. This is the **primary structure** for organizing reports by staff.

```
staff_reports/{staffId}/reports/{reportId}
  ├── id: string
  ├── studentName: string
  ├── studentId: string
  ├── studentEmail: string
  ├── staffMemberId: string
  ├── staffMemberName: string
  ├── staffMemberEmail: string
  ├── title: string
  ├── description: string
  ├── priority: string (Low, Medium, High, Urgent)
  ├── status: string (Pending, In Progress, Resolved, Closed)
  ├── category: string (optional)
  ├── attachmentUrl: string (optional)
  ├── studentDepartment: string (optional)
  ├── createdAt: string (ISO8601)
  └── updatedAt: string (ISO8601)
```

**Example:**
- `staff_reports/5/reports/{reportId}` - All reports for Dr. A. Tamilarasi
- `staff_reports/6/reports/{reportId}` - All reports for Dr. M. Pyingkodi
- `staff_reports/7/reports/{reportId}` - All reports for Dr. P. Vijayakumar

### 4. **all_reports** Collection (Central Repository)
A centralized collection containing all reports for admin purposes and cross-staff queries.

```
all_reports/{reportId}
  └── [Same structure as staff_reports/{staffId}/reports/{reportId}]
```

## 📦 Data Models

### StaffMember Model
```dart
class StaffMember {
  final String id;
  final String name;
  final String department;
  final String position;
  final String email;
  final String phone;
  final String avatar;
}
```

### IssueReport Model
```dart
class IssueReport {
  final String id;
  final String studentName;
  final String studentId;
  final String studentEmail;
  final String staffMemberId;
  final String staffMemberName;
  final String staffMemberEmail;
  final String title;
  final String description;
  final String priority;
  final DateTime createdAt;
  final String status;
  final String? category;
  final String? attachmentUrl;
  final String? studentDepartment;
}
```

## 🔄 How Reports Work

### When a Student Submits a Report:

1. **Student fills out the form** with:
   - Selected staff member
   - Issue title
   - Issue description
   - Priority level
   - Optional: Category, attachment

2. **Report is saved in TWO locations:**
   ```dart
   // Location 1: Staff-specific collection
   staff_reports/{staffMemberId}/reports/{reportId}
   
   // Location 2: Central collection
   all_reports/{reportId}
   ```

3. **Benefits of this structure:**
   - ✅ Each staff member can easily query their own reports
   - ✅ Central location for admin/analytics
   - ✅ Efficient queries without complex filtering
   - ✅ Staff-specific dashboards are fast

### Querying Reports:

```dart
// Get all reports for a specific staff member
List<IssueReport> reports = await FirebaseService.getReportsForStaff('5');

// Get all reports by a student
List<IssueReport> myReports = await FirebaseService.getReportsByStudent('STUDENT123');

// Get all reports (admin view)
List<IssueReport> allReports = await FirebaseService.getAllReports();

// Get reports by status for a staff member
List<IssueReport> pendingReports = await FirebaseService.getReportsByStatus('5', 'Pending');
```

## 🔐 Security Rules

The Firestore security rules are configured to:

### Users Collection
- Users can only read/write their own user document
- Authenticated users can create new user documents

### Staff Members Collection
- All authenticated users can read staff members
- Only authenticated users can write (for initialization)

### All Reports Collection
- Authenticated users can read/write all reports
- Students can create reports
- Future: Implement role-based access control

### Staff Reports Collection
- Authenticated users can read/write
- Each staff member can access their reports
- Future: Restrict to staff member's own collection

## 💻 Usage Examples

### Initialize Staff Members (One-time setup)
```dart
// This runs automatically on app startup
await InitializeFirestore.initializeIfNeeded();
```

### Submit a Report
```dart
final report = IssueReport(
  id: 'unique-id',
  studentName: 'John Doe',
  studentId: 'STUDENT123',
  studentEmail: 'john@kongu.ac.in',
  staffMemberId: '5',
  staffMemberName: 'Dr. A. Tamilarasi',
  staffMemberEmail: 'detamil@kongu.ac.in',
  title: 'Library Access Issue',
  description: 'Cannot access digital library resources',
  priority: 'High',
  createdAt: DateTime.now(),
  status: 'Pending',
);

String reportId = await FirebaseService.submitReport(report);
```

### Get Staff-Specific Reports
```dart
// Get all reports for Dr. A. Tamilarasi (staffId: 5)
List<IssueReport> reports = await FirebaseService.getReportsForStaff('5');

print('Found ${reports.length} reports for Dr. A. Tamilarasi');
```

### Update Report Status
```dart
await FirebaseService.updateReportStatus(
  'report-id',
  '5', // staffId
  'In Progress'
);
```

### Real-time Updates (Streams)
```dart
// Listen to real-time updates for a staff member's reports
StreamBuilder<List<IssueReport>>(
  stream: FirebaseService.streamReportsForStaff('5'),
  builder: (context, snapshot) {
    if (snapshot.hasData) {
      final reports = snapshot.data!;
      return ListView.builder(
        itemCount: reports.length,
        itemBuilder: (context, index) {
          return ListTile(
            title: Text(reports[index].title),
            subtitle: Text(reports[index].status),
          );
        },
      );
    }
    return CircularProgressIndicator();
  },
);
```

## 🚀 Initialization

The app automatically initializes staff members on first run:

1. **In `lib/main.dart`:**
   ```dart
   void main() async {
     WidgetsFlutterBinding.ensureInitialized();
     await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
     
     // Initialize Firestore data (staff members) if needed
     await InitializeFirestore.initializeIfNeeded();
     
     runApp(StudentIssueReporterApp());
   }
   ```

2. **Staff data is taken from `lib/data/sample_data.dart`**

3. **Only runs once** - checks if staff members already exist

## 📊 Available Staff Members

| ID | Name | Department | Position |
|----|------|------------|----------|
| 5 | Dr. A. Tamilarasi | MCA | Academic Advisor |
| 6 | Dr. M. Pyingkodi | MCA | Association Coordinator |
| 7 | Dr. P. Vijayakumar | MCA | Library in Charge |
| 10 | Dr. S. Hemalatha | MCA | Lab in Charge |
| 11 | Dr. L. Rahunathan | MCA | Placement & Training Coordinator |
| 12 | Dr. M. Jagadeesan | MCA | Facilities Coordinator |

## 🔧 Firebase Service Methods

### Staff Management
- `initializeStaffMembers(List<StaffMember>)` - Initialize staff in Firestore
- `getAllStaffMembers()` - Get all staff members
- `getStaffByDepartment(String)` - Get staff by department
- `getStaffMemberById(String)` - Get specific staff member

### Report Management
- `submitReport(IssueReport)` - Submit a new report
- `getReportsForStaff(String)` - Get all reports for a staff member
- `getReportsByStudent(String)` - Get reports by student
- `getAllReports()` - Get all reports (admin)
- `updateReportStatus(String, String, String)` - Update report status
- `getReportById(String)` - Get specific report
- `deleteReport(String, String)` - Delete a report
- `getReportsCountForStaff(String)` - Get count of reports
- `getReportsByStatus(String, String)` - Get reports by status
- `streamReportsForStaff(String)` - Real-time stream of reports
- `streamAllReports()` - Real-time stream of all reports

## 📝 Notes

1. **Dual Storage**: Reports are stored in both staff-specific collections and a central collection for flexibility and performance.

2. **Scalability**: This structure scales well as the number of staff members and reports grows.

3. **Queries**: Staff-specific queries are very efficient since they don't need to filter through all reports.

4. **Real-time**: Both staff-specific and all-reports collections support real-time updates via Firestore streams.

5. **Future Enhancements**:
   - Add role-based access control (student vs staff vs admin)
   - Add report comments/discussions
   - Add email notifications
   - Add report analytics dashboard
   - Add report attachments (images/files)

## 🔗 Related Files

- `lib/models/staff_member.dart` - StaffMember data model
- `lib/models/issue_report.dart` - IssueReport data model
- `lib/services/firebase_service.dart` - Firebase operations
- `lib/utils/initialize_firestore.dart` - Firestore initialization
- `lib/data/sample_data.dart` - Staff member data
- `firestore.rules` - Security rules

