RR# Student Issue Reporter - Flutter App

A Flutter application that allows students to report issues directly to specific staff members. The app provides an intuitive interface for students to select appropriate staff members and submit detailed issue reports.

## Features

- **Staff Selection**: Browse and search through available staff members by department
- **Issue Reporting**: Submit detailed issue reports with validation
- **Priority Levels**: Set priority levels (Low, Medium, High, Urgent)
- **Category Classification**: Categorize issues (Academic, Technical, Administrative, etc.)
- **Confirmation System**: Receive confirmation and tracking information
- **Modern UI**: Clean, responsive design with Material Design 3

## Screens

1. **Home Screen**: Welcome screen with app overview and quick stats
2. **Staff Selection**: Browse and search staff members by department
3. **Report Form**: Detailed form for submitting issue reports
4. **Confirmation**: Success screen with report summary and next steps

## Getting Started

### Prerequisites

- Flutter SDK (3.0.0 or higher)
- Dart SDK
- Android Studio / VS Code with Flutter extensions
- Android device/emulator or iOS simulator

### Installation

1. **Clone or download the project files**

2. **Navigate to the project directory**
   ```bash
   cd "C:\Users\DINESH\AndroidStudioProjects\mini project"
   ```

3. **Get Flutter dependencies**
   ```bash
   flutter pub get
   ```

4. **Run the app**
   ```bash
   flutter run
   ```

### Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/
│   ├── staff_member.dart     # Staff member data model
│   └── issue_report.dart     # Issue report data model
├── data/
│   └── sample_data.dart     # Sample staff data and constants
└── screens/
    ├── home_screen.dart              # Home/welcome screen
    ├── staff_selection_screen.dart   # Staff member selection
    ├── report_form_screen.dart       # Issue submission form
    └── confirmation_screen.dart      # Success confirmation
```

## Sample Data

The app includes sample staff members from various departments:

- **Computer Science**: Dr. Sarah Johnson (Head of Department)
- **Mathematics**: Prof. Michael Chen (Professor)
- **Student Affairs**: Dr. Emily Rodriguez (Student Counselor)
- **IT Support**: Mr. David Thompson (IT Administrator)
- **Academic Affairs**: Dr. Lisa Wang (Academic Advisor)
- **Facilities**: Mr. James Wilson (Facilities Manager)
- **Library Services**: Dr. Maria Garcia (Librarian)
- **Physics**: Prof. Robert Kim (Department Head)

## Key Features

### Staff Selection
- Search functionality by name, department, or position
- Department filtering with chips
- Staff member cards with contact information
- Avatar representation for each staff member

### Issue Reporting
- Form validation for all required fields
- Priority level selection with visual indicators
- Category classification
- Student information collection
- Detailed description requirements

### User Experience
- Modern Material Design 3 components
- Responsive layout
- Loading states and animations
- Success confirmations
- Clear navigation flow

## Customization

### Adding New Staff Members
Edit `lib/data/sample_data.dart` to add new staff members:

```dart
StaffMember(
  id: 'unique_id',
  name: 'Staff Name',
  department: 'Department',
  position: 'Position',
  email: 'email@university.edu',
  phone: '+1-555-XXXX',
  avatar: '👤', // Emoji or icon
),
```

### Modifying Categories
Update the `issueCategories` list in `sample_data.dart`:

```dart
static const List<String> issueCategories = [
  'Academic',
  'Technical',
  'Administrative',
  'Facilities',
  'Personal',
  'Custom Category', // Add your categories
];
```

## Future Enhancements

- Backend integration for real data persistence
- Push notifications for status updates
- File attachment support
- Report history and tracking
- Staff response system
- Email integration
- Report analytics dashboard

## Troubleshooting

### Common Issues

1. **Flutter not found**: Ensure Flutter SDK is installed and added to PATH
2. **Dependencies issues**: Run `flutter clean` then `flutter pub get`
3. **Build errors**: Check Flutter and Dart versions compatibility
4. **Emulator issues**: Ensure Android/iOS emulator is running

### Debug Mode
Run in debug mode for detailed error information:
```bash
flutter run --debug
```

## License

This project is created for educational purposes as part of a mini project.
