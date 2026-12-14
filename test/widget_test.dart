import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:student/main.dart';
import 'package:student/models/student_model.dart';
import 'package:student/providers/notice_provider.dart';
import 'package:student/providers/student_provider.dart';
import 'package:student/services/notice_service.dart';

void main() {
  testWidgets('toggles attendance and filters via StudentProvider', (
    tester,
  ) async {
    final provider = StudentProvider(
      initialStudents: const <StudentModel>[
        StudentModel(
          id: '1',
          rollNo: 1,
          name: 'Aarav',
          guardianPhone: '9876543210',
        ),
        StudentModel(id: '2', rollNo: 2, name: 'Maya', isPresent: false),
      ],
    );

    await tester.pumpWidget(MainApp(studentProvider: provider));

    expect(find.text('Aarav'), findsOneWidget);
    expect(find.text('Maya'), findsOneWidget);
    expect(find.text('No guardian phone • Absent'), findsOneWidget);

    // Toggle Aarav from present to absent via the first Switch.
    await tester.tap(find.byType(Switch).first);
    await tester.pump();

    expect(provider.findById('1')?.isPresent, isFalse);
    expect(provider.absentCount, 2);
    expect(provider.presentCount, 0);

    // Filter to Present -> list becomes empty.
    await tester.tap(find.widgetWithText(ChoiceChip, 'Present'));
    await tester.pump();

    expect(find.text('No students match this filter.'), findsOneWidget);
  });

  testWidgets('adds and removes a student through StudentProvider', (
    tester,
  ) async {
    final provider = StudentProvider(initialStudents: const <StudentModel>[]);

    await tester.pumpWidget(MainApp(studentProvider: provider));
    expect(find.text('No students match this filter.'), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextFormField, 'Roll No'), '7');
    await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Riya');
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pumpAndSettle();

    expect(provider.totalCount, 1);
    expect(find.text('Riya'), findsOneWidget);
    expect(find.text('No guardian phone • Present'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pump();

    expect(provider.totalCount, 0);
    expect(find.text('Riya'), findsNothing);
  });

  testWidgets('renders single-column ListView on mobile (<600px) and 2-column GridView on tablet/desktop (>=600px)', (
    tester,
  ) async {
    final provider = StudentProvider(
      initialStudents: const <StudentModel>[
        StudentModel(id: '1', rollNo: 1, name: 'Aarav'),
        StudentModel(id: '2', rollNo: 2, name: 'Maya', isPresent: false),
      ],
    );

    addTearDown(() => tester.view.resetPhysicalSize());
    addTearDown(() => tester.view.resetDevicePixelRatio());
    tester.view.devicePixelRatio = 1.0;

    // Mobile width (<600px) -> ListView.builder
    tester.view.physicalSize = const Size(400, 800);
    await tester.pumpWidget(MainApp(studentProvider: provider));

    expect(find.byType(ListView), findsOneWidget);
    expect(find.byType(GridView), findsNothing);

    // Tablet/desktop breakpoint (>=600px) -> 2-column GridView.builder
    tester.view.physicalSize = const Size(600, 800);
    await tester.pumpWidget(MainApp(studentProvider: provider));

    expect(find.byType(GridView), findsOneWidget);
    expect(find.byType(ListView), findsNothing);
    final grid = tester.widget<GridView>(find.byType(GridView));
    final delegate = grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
    expect(delegate.crossAxisCount, 2);
  });

  testWidgets('searches by name or roll number in real time and preserves toggled attendance', (
    tester,
  ) async {
    final provider = StudentProvider(
      initialStudents: const <StudentModel>[
        StudentModel(id: '1', rollNo: 101, name: 'Aarav'),
        StudentModel(id: '2', rollNo: 202, name: 'Maya'),
      ],
    );

    await tester.pumpWidget(MainApp(studentProvider: provider));

    // Filter by name in real time.
    await tester.enterText(find.byType(TextField), 'maya');
    await tester.pump();

    expect(find.text('Maya'), findsOneWidget);
    expect(find.text('Aarav'), findsNothing);

    // Toggle Maya absent while filtered.
    await tester.tap(find.byType(Switch).first);
    await tester.pump();
    expect(provider.findById('2')?.isPresent, isFalse);

    // Clear search using the clear icon button.
    await tester.tap(find.byIcon(Icons.clear));
    await tester.pump();

    expect(find.text('Aarav'), findsOneWidget);
    expect(find.text('Maya'), findsOneWidget);
    expect(find.text('No guardian phone • Absent'), findsOneWidget);

    // Filter by roll number.
    await tester.enterText(find.byType(TextField), '101');
    await tester.pump();

    expect(find.text('Aarav'), findsOneWidget);
    expect(find.text('Maya'), findsNothing);
    expect(provider.findById('2')?.isPresent, isFalse);
  });

  testWidgets('switches to Notices tab and displays fetched notices', (
    tester,
  ) async {
    final studentProvider = StudentProvider(initialStudents: const <StudentModel>[]);
    final noticeClient = MockClient((request) async {
      return http.Response(
        jsonEncode(<Map<String, dynamic>>[
          <String, dynamic>{
            'id': 1,
            'title': 'Science Fair Circular',
            'body': 'Submit project abstracts by Wednesday.',
          },
          <String, dynamic>{
            'id': 2,
            'title': 'Library Hours',
            'body': 'Extended hours during exam week.',
          },
        ]),
        200,
      );
    });
    final noticeProvider = NoticeProvider(
      service: NoticeService(client: noticeClient),
    );

    await tester.pumpWidget(
      MainApp(
        studentProvider: studentProvider,
        noticeProvider: noticeProvider,
      ),
    );

    // Switch to the second tab (Notices).
    await tester.tap(find.text('Notices'));
    await tester.pumpAndSettle();

    expect(find.text('School Notices'), findsOneWidget);
    expect(find.text('Science Fair Circular'), findsOneWidget);
    expect(find.text('Submit project abstracts by Wednesday.'), findsOneWidget);
    expect(find.text('Library Hours'), findsOneWidget);

    // Tap a notice card to open the full circular dialog.
    await tester.tap(find.text('Science Fair Circular'));
    await tester.pumpAndSettle();

    expect(find.text('Notice #1: Science Fair Circular'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
  });

  testWidgets('saves attendance offline and reloads it automatically on reopen', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});

    await tester.pumpWidget(const MainApp(key: ValueKey<String>('first-run')));
    await tester.pumpAndSettle();

    // Default roster starts with 2 present (Aarav, Liam) and 1 absent (Maya).
    // Toggle the first student (Aarav) to absent, then tap Save Offline.
    await tester.tap(find.byType(Switch).first);
    await tester.pump();

    await tester.tap(find.text('Save Offline'));
    await tester.pumpAndSettle();

    expect(
      find.text('Attendance saved offline (3 students).'),
      findsOneWidget,
    );

    // Replace widget tree with a new MainApp (simulating hot restart / reopen).
    await tester.pumpWidget(const MainApp(key: ValueKey<String>('reopened')));
    await tester.pumpAndSettle();

    // Aarav should still be absent (first switch is false) after reload.
    final firstSwitch = tester.widget<Switch>(find.byType(Switch).first);
    expect(firstSwitch.value, isFalse);
    expect(find.text('+91 98765 43210 • Absent'), findsOneWidget);
  });

  testWidgets('blocks Fee Defaulter Report for Teacher and allows School Admin via GoRouter', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await tester.pumpWidget(const MainApp(key: ValueKey<String>('role-test')));
    await tester.pumpAndSettle();

    // Default role is Teacher; tapping Fee Defaulter Report should be blocked.
    expect(find.text('Teacher'), findsOneWidget);
    await tester.tap(find.text('Fee Defaulter Report'));
    await tester.pumpAndSettle();

    expect(
      find.text('Access Denied: Admin privileges required'),
      findsOneWidget,
    );
    expect(find.text('RESTRICTED ROUTE'), findsOneWidget);
    expect(find.text('Switch to Admin'), findsOneWidget);
    expect(find.text('School Admin Financial Report'), findsNothing);

    // Dismiss the access denied dialog.
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    // Toggle role switcher in the AppBar from Teacher to School Admin.
    await tester.tap(find.text('Teacher'));
    await tester.pumpAndSettle();
    expect(find.text('School Admin'), findsOneWidget);

    // Now Fee Defaulter Report opens cleanly.
    await tester.tap(find.text('Fee Defaulter Report'));
    await tester.pumpAndSettle();

    expect(find.text('School Admin Financial Report'), findsOneWidget);
  });
}
