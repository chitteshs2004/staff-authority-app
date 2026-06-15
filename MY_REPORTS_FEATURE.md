# My Reports Feature - View Submitted Report Status

## 🎯 Feature Overview

Students can now view all their submitted reports and track their status in real-time!

## ✨ What's New

### 1. **My Reports Screen** (`lib/screens/my_reports_screen.dart`)
A comprehensive screen that displays all reports submitted by the current student.

**Features:**
- ✅ View all your submitted reports
- ✅ Filter by status (All, Pending, In Progress, Resolved, Closed)
- ✅ Color-coded status badges
- ✅ Priority indicators (Urgent, High, Medium, Low)
- ✅ Tap on any report to view full details
- ✅ Pull-to-refresh functionality
- ✅ Beautiful, modern UI with animations

### 2. **Navigation from Home Screen**
Two ways to access "My Reports":

**Option 1: Primary Buttons**
- Right next to "New Report" button
- Purple button with assignment icon

**Option 2: Feature Card**
- Bottom feature cards section
- Purple "My Reports" card (replaces "Real-time Updates")

## 📱 How to Use

### View Your Reports:

1. **From Home Screen:**
   - Tap the **"My Reports"** button (purple button next to "New Report")
   - OR tap the **"My Reports"** feature card at the bottom

2. **Filter Reports:**
   - Use the filter chips at the top:
     - **All** - Shows all reports
     - **Pending** - Shows reports waiting for review
     - **In Progress** - Shows reports being worked on
     - **Resolved** - Shows completed reports
     - **Closed** - Shows archived reports

3. **View Report Details:**
   - Tap any report card
   - Bottom sheet slides up with full details:
     - Title & Description
     - Status & Priority
     - Staff member assigned
     - Category (if provided)
     - Submission date
     - Report ID

4. **Refresh Reports:**
   - Pull down to refresh
   - Or tap the refresh icon in the app bar

## 🎨 UI Features

### Status Colors:
- 🟠 **Pending** - Orange (waiting for attention)
- 🔵 **In Progress** - Blue (being worked on)
- 🟢 **Resolved** - Green (completed)
- ⚫ **Closed** - Grey (archived)

### Priority Colors:
- 🔴 **Urgent** - Red
- 🟠 **High** - Orange
- 🔵 **Medium** - Blue
- 🟢 **Low** - Green

### Each Report Card Shows:
- Status badge with icon
- Priority badge with icon
- Report title (truncated if long)
- Description preview (first 2 lines)
- Staff member name
- Submission date (human-readable: "Today", "Yesterday", "X days ago")

### Report Details Modal:
- Expandable bottom sheet
- Full report information
- Status and priority at the top
- All details organized with icons
- Report ID for reference

## 🔧 Technical Details

### Data Flow:

```
My Reports Screen
    ↓
Firebase Service (getReportsByStudent)
    ↓
Query: all_reports collection
    ↓
Filter by: studentId
    ↓
Display: Sorted by createdAt (newest first)
```

### Firebase Query:
```dart
FirebaseFirestore.instance
  .collection('all_reports')
  .where('studentId', isEqualTo: studentId)
  .orderBy('createdAt', descending: true)
```

### Filtering:
- Client-side filtering by status
- Real-time filter as you select different chips
- Counts automatically update

## 📊 Empty States

### No Reports at All:
- Shows friendly message: "No reports yet"
- Suggests: "Submit your first report to get started"

### No Reports in Filter:
- Shows: "No [Status] reports"
- Suggests: "Try selecting a different filter"

## 🔄 Refresh Options

1. **Manual Refresh:**
   - Tap refresh icon in app bar
   - Shows loading indicator

2. **Pull to Refresh:**
   - Pull down on the list
   - Native Android/iOS refresh indicator

## 🚀 Testing the Feature

### 1. Submit Some Test Reports:
```
1. Go to Home → New Report
2. Select a staff member
3. Fill out the form with:
   - Title: "Test Report 1"
   - Description: "Testing the report system"
   - Priority: High
   - Category: Academic
4. Submit
5. Repeat 2-3 times with different data
```

### 2. View Your Reports:
```
1. Go to Home → My Reports
2. You should see all submitted reports
3. Try different status filters
4. Tap on a report to see details
```

### 3. Check in Firebase Console:
```
Firestore Database → all_reports
- Verify reports are stored correctly
- Check studentId field matches your ID
```

## 📝 Important Notes

### Student Identification:
- Reports are fetched using `studentId` from user's Firestore document
- Make sure the `studentId` field is populated during signup
- If no studentId, reports won't be found

### Real-time Updates:
- Currently loads data on screen open
- Pull to refresh for latest data
- Future: Can be converted to real-time stream

### Offline Support:
- Reports are cached by Firebase
- Works offline with cached data
- Syncs when connection restored

## 🔮 Future Enhancements

Potential additions for the future:

1. **Real-time Status Updates:**
   - Stream-based updates instead of pull-to-refresh
   - Live notifications when status changes

2. **Report Comments:**
   - Staff can add comments
   - Two-way communication

3. **Report Attachments:**
   - View attached images/files
   - Download attachments

4. **Report Analytics:**
   - Personal statistics dashboard
   - Average resolution time
   - Most common issues

5. **Report History Search:**
   - Search by title/description
   - Date range filters
   - Staff member filter

6. **Status Change Notifications:**
   - Push notifications when status updates
   - Email notifications

7. **Report Ratings:**
   - Rate staff response
   - Feedback on resolution

## 🛠️ Code Structure

```
lib/screens/my_reports_screen.dart
├── MyReportsScreen (StatefulWidget)
├── _MyReportsScreenState
│   ├── _loadReports() - Fetches reports from Firebase
│   ├── _filteredReports - Getter for filtered list
│   ├── _getStatusColor() - Returns color for status
│   ├── _getStatusIcon() - Returns icon for status
│   ├── _getPriorityColor() - Returns color for priority
│   ├── _getPriorityIcon() - Returns icon for priority
│   ├── build() - Main UI
│   ├── _buildFilterChip() - Status filter chip
│   ├── _buildReportCard() - Individual report card
│   ├── _showReportDetails() - Modal bottom sheet
│   ├── _buildDetailRow() - Detail row in modal
│   ├── _formatDate() - Human-readable date
│   └── _formatDateDetailed() - Detailed date format
```

## ✅ Checklist

After implementing this feature, verify:

- [x] My Reports screen created
- [x] Navigation from home screen added (2 locations)
- [x] Status filters working
- [x] Report cards display correctly
- [x] Report details modal opens
- [x] Empty states show properly
- [x] Pull-to-refresh works
- [x] Colors and icons display correctly
- [x] No linter errors
- [x] Responsive on different screen sizes

## 🎉 Benefits

1. **Transparency:** Students can see exactly where their reports are in the process
2. **Accountability:** Staff members are visible on each report
3. **Peace of Mind:** Students know their issues are being tracked
4. **Better Communication:** Clear status updates reduce follow-up questions
5. **History:** Students can reference past reports

---

**Enjoy tracking your reports!** 📊✨

