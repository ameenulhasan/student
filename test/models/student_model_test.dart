import 'package:flutter_test/flutter_test.dart';
import 'package:student/models/student_model.dart';

void main() {
  group('StudentModel', () {
    test('defaults isPresent to true and guardianPhone to null', () {
      const student = StudentModel(
        id: 'stu-1',
        rollNo: 101,
        name: 'Aarav',
      );

      expect(student.id, 'stu-1');
      expect(student.rollNo, 101);
      expect(student.name, 'Aarav');
      expect(student.guardianPhone, isNull);
      expect(student.isPresent, isTrue);
    });

    test('supports copyWith including clearing guardianPhone', () {
      const student = StudentModel(
        id: 'stu-1',
        rollNo: 101,
        name: 'Aarav',
        guardianPhone: '9876543210',
      );

      final absent = student.copyWith(isPresent: false);
      expect(absent.isPresent, isFalse);
      expect(absent.guardianPhone, '9876543210');

      final cleared = student.copyWith(clearGuardianPhone: true);
      expect(cleared.guardianPhone, isNull);
    });

    test('serializes to and from JSON with default isPresent', () {
      final fromMap = StudentModel.fromJson(<String, dynamic>{
        'id': 'stu-2',
        'rollNo': 102,
        'name': 'Maya',
      });

      expect(fromMap.guardianPhone, isNull);
      expect(fromMap.isPresent, isTrue);

      const full = StudentModel(
        id: 'stu-3',
        rollNo: 103,
        name: 'Liam',
        guardianPhone: '555-0199',
        isPresent: false,
      );

      expect(StudentModel.fromJson(full.toJson()), full);
    });
  });
}
