import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';
import 'utils/initialize_firestore.dart';
import 'services/notification_service.dart';
import 'screens/splash_screen.dart';
import 'screens/simple_login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/edit_profile_screen.dart';
import 'screens/staff_selection_screen.dart';
import 'screens/report_form_screen.dart';
import 'screens/confirmation_screen.dart';
import 'screens/chatbot_screen.dart';
import 'screens/debug_screen.dart';

// Global key to access theme notifier from anywhere
final GlobalKey<StudentIssueReporterAppState> themeKey = GlobalKey();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize Notification Service
  try {
    await NotificationService().initialize();
    print('✅ Notification service initialized');
  } catch (e) {
    print('⚠️ Non-critical: Failed to initialize notification service: $e');
  }

  // Initialize Firestore data (staff members) if needed
  try {
    await InitializeFirestore.initializeIfNeeded();
  } catch (e) {
    print('⚠️ Non-critical: Failed to initialize Firestore data: $e');
  }

  runApp(StudentIssueReporterApp(key: themeKey));
}

class StudentIssueReporterApp extends StatefulWidget {
  const StudentIssueReporterApp({super.key});

  @override
  State<StudentIssueReporterApp> createState() =>
      StudentIssueReporterAppState();
}

class StudentIssueReporterAppState extends State<StudentIssueReporterApp> {
  ThemeMode _themeMode = ThemeMode.light;

  @override
  void initState() {
    super.initState();
    _loadThemeMode();
  }

  Future<void> _loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool('isDarkMode') ?? false;
    setState(() {
      _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    });
  }

  Future<void> toggleTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final newMode =
        _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    await prefs.setBool('isDarkMode', newMode == ThemeMode.dark);
    setState(() {
      _themeMode = newMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Student Issue Reporter',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ).copyWith(
          surface: const Color(0xFF121212),
          surfaceContainerHighest: const Color(0xFF1E1E1E),
        ),
        scaffoldBackgroundColor: const Color(0xFF121212),
        cardColor: const Color(0xFF1E1E1E),
      ),
      themeMode: _themeMode,
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/simple_login': (context) => const SimpleLoginScreen(),
        '/signup': (context) => const SignupScreen(),
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const HomeScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/chatbot': (context) => const ChatbotScreen(),
        '/debug': (context) => const DebugScreen(),
      },
      onGenerateRoute: (settings) {
        // Handle dynamic routes with parameters
        switch (settings.name) {
          case '/edit_profile':
            final args = settings.arguments as Map<String, dynamic>?;
            if (args != null) {
              return MaterialPageRoute(
                builder: (context) => EditProfileScreen(userData: args),
              );
            }
            break;
          case '/staff_selection':
            return MaterialPageRoute(
              builder: (context) => const StaffSelectionScreen(),
            );
          case '/report_form':
            final args = settings.arguments as Map<String, dynamic>?;
            if (args != null) {
              return MaterialPageRoute(
                builder: (context) => ReportFormScreen(
                  selectedStaff: args['selectedStaff'],
                ),
              );
            }
            break;
          case '/confirmation':
            final args = settings.arguments as Map<String, dynamic>?;
            if (args != null) {
              return MaterialPageRoute(
                builder: (context) => ConfirmationScreen(
                  report: args['report'],
                  staffMember: args['staffMember'],
                ),
              );
            }
            break;
        }
        return null;
      },
    );
  }
}
