import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:student/models/student_model.dart';
import 'package:student/providers/student_provider.dart';

void main() {
  group('StudentProvider', () {
    test('exposes initial counts and unmodifiable student list', () {
      final provider = StudentProvider(
        initialStudents: const <StudentModel>[
          StudentModel(id: '1', rollNo: 1, name: 'Aarav'),
          StudentModel(id: '2', rollNo: 2, name: 'Maya', isPresent: false),
        ],
      );

      expect(provider.totalCount, 2);
      expect(provider.presentCount, 1);
      expect(provider.absentCount, 1);
      expect(
        () => provider.students.add(
          const StudentModel(id: '3', rollNo: 3, name: 'Liam'),
        ),
        throwsUnsupportedError,
      );
    });

    test('adds, updates, toggles, and removes students with notifications', () {
      final provider = StudentProvider(initialStudents: const <StudentModel>[]);
      var notifications = 0;
      provider.addListener(() => notifications++);

      const student = StudentModel(id: 's1', rollNo: 10, name: 'Neha');
      provider.addStudent(student);
      expect(provider.totalCount, 1);
      expect(provider.presentCount, 1);
      expect(notifications, 1);

      // Duplicate ID is ignored.
      provider.addStudent(student);
      expect(notifications, 1);

      provider.toggleAttendance('s1');
      expect(provider.findById('s1')?.isPresent, isFalse);
      expect(provider.absentCount, 1);
      expect(notifications, 2);

      provider.updateStudent(student.copyWith(guardianPhone: '555-0100'));
      expect(provider.findById('s1')?.guardianPhone, '555-0100');
      expect(notifications, 3);

      provider.removeStudent('s1');
      expect(provider.totalCount, 0);
      expect(notifications, 4);
    });

    test('filters students and supports markAllPresent / markAllAbsent', () {
      final provider = StudentProvider(
        initialStudents: const <StudentModel>[
          StudentModel(id: '1', rollNo: 1, name: 'Aarav'),
          StudentModel(id: '2', rollNo: 2, name: 'Maya', isPresent: false),
        ],
      );

      provider.setFilter(AttendanceFilter.absent);
      expect(provider.filteredStudents.map((s) => s.id), <String>['2']);

      provider.markAllPresent();
      expect(provider.presentCount, 2);
      expect(provider.filteredStudents, isEmpty);

      provider.setFilter(AttendanceFilter.all);
      provider.markAllAbsent();
      expect(provider.absentCount, 2);
      expect(provider.presentCount, 0);
    });

    test('searches by name or roll number without losing attendance state', () {
      final provider = StudentProvider(
        initialStudents: const <StudentModel>[
          StudentModel(id: '1', rollNo: 101, name: 'Aarav Sharma'),
          StudentModel(id: '2', rollNo: 205, name: 'Maya Patel'),
        ],
      );

      // Search by name (case-insensitive).
      provider.setSearchQuery('maya');
      expect(provider.filteredStudents.map((s) => s.id), <String>['2']);

      // Toggle attendance while filtered.
      provider.toggleAttendance('2');
      expect(provider.findById('2')?.isPresent, isFalse);

      // Search by roll number.
      provider.setSearchQuery('101');
      expect(provider.filteredStudents.map((s) => s.id), <String>['1']);

      // Clear search and verify toggled attendance status is preserved.
      provider.setSearchQuery('');
      expect(provider.filteredStudents.length, 2);
      expect(provider.findById('2')?.isPresent, isFalse);
      expect(provider.findById('1')?.isPresent, isTrue);
    });

    test('persists and reloads attendance list via SharedPreferences', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});

      final provider = StudentProvider(
        initialStudents: const <StudentModel>[
          StudentModel(id: '1', rollNo: 1, name: 'Aarav', isPresent: true),
          StudentModel(id: '2', rollNo: 2, name: 'Maya', isPresent: false),
        ],
      );

      provider.toggleAttendance('1');
      provider.toggleAttendance('2');
      final saved = await provider.saveOffline();
      expect(saved, isTrue);

      // Simulate hot restart / reopen with a fresh provider instance.
      final reloadedProvider = StudentProvider();
      await reloadedProvider.loadSavedAttendance();

      expect(reloadedProvider.totalCount, 2);
      expect(reloadedProvider.findById('1')?.isPresent, isFalse);
      expect(reloadedProvider.findById('2')?.isPresent, isTrue);
    });
  });
}
