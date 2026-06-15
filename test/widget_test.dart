import 'package:flutter_test/flutter_test.dart';

import 'package:student_issue_reporter/main.dart';

void main() {
  testWidgets('App starts and shows home screen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const StudentIssueReporterApp());

    // Verify that the app title is displayed
    expect(find.text('Student Issue Reporter'), findsOneWidget);
    
    // Verify that the main content is displayed
    expect(find.text('Report an Issue'), findsOneWidget);
    expect(find.text('Start New Report'), findsOneWidget);
  });
}
