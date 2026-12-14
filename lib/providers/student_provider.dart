import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:student/models/student_model.dart';
import 'package:student/services/student_storage_service.dart';

/// Filter options for viewing the student attendance list.
enum AttendanceFilter { all, present, absent }

/// Manages the list-wide student roster and attendance state via [ChangeNotifier].
class StudentProvider extends ChangeNotifier {
  StudentProvider({
    List<StudentModel>? initialStudents,
    StudentStorageService? storageService,
  }) : _students = List<StudentModel>.from(initialStudents ?? _defaultStudents),
       _storageService = storageService ?? StudentStorageService();

  static const List<StudentModel> _defaultStudents = <StudentModel>[
    StudentModel(
      id: 'stu-1',
      rollNo: 1,
      name: 'Aarav Sharma',
      guardianPhone: '+91 98765 43210',
    ),
    StudentModel(
      id: 'stu-2',
      rollNo: 2,
      name: 'Maya Patel',
      guardianPhone: null,
      isPresent: false,
    ),
    StudentModel(
      id: 'stu-3',
      rollNo: 3,
      name: 'Liam Verma',
      guardianPhone: '+91 91234 56789',
    ),
  ];

  final List<StudentModel> _students;
  final StudentStorageService _storageService;
  AttendanceFilter _filter = AttendanceFilter.all;
  String _searchQuery = '';
  bool _isSaving = false;
  bool _hasLoadedFromStorage = false;
  DateTime? _lastSavedAt;

  /// All students in the roster as an unmodifiable view.
  UnmodifiableListView<StudentModel> get students =>
      UnmodifiableListView<StudentModel>(_students);

  /// Active attendance filter.
  AttendanceFilter get filter => _filter;

  /// Active search query matching student names or roll numbers.
  String get searchQuery => _searchQuery;

  /// Whether an offline save operation is currently in progress.
  bool get isSaving => _isSaving;

  /// Whether saved attendance has been loaded from local storage.
  bool get hasLoadedFromStorage => _hasLoadedFromStorage;

  /// Timestamp of the most recent successful offline save, if any.
  DateTime? get lastSavedAt => _lastSavedAt;

  /// Students matching the active [filter] and [searchQuery].
  UnmodifiableListView<StudentModel> get filteredStudents {
    final normalizedQuery = _searchQuery.trim().toLowerCase();
    final Iterable<StudentModel> matches = _students.where((student) {
      final matchesFilter = switch (_filter) {
        AttendanceFilter.all => true,
        AttendanceFilter.present => student.isPresent,
        AttendanceFilter.absent => !student.isPresent,
      };
      if (!matchesFilter) return false;
      if (normalizedQuery.isEmpty) return true;
      return student.name.toLowerCase().contains(normalizedQuery) ||
          student.rollNo.toString().contains(normalizedQuery);
    });
    return UnmodifiableListView<StudentModel>(matches);
  }

  /// Total number of students in the roster.
  int get totalCount => _students.length;

  /// Number of students currently marked present.
  int get presentCount => _students.where((s) => s.isPresent).length;

  /// Number of students currently marked absent.
  int get absentCount => _students.length - presentCount;

  /// Returns the student with [id], or `null` if not found.
  StudentModel? findById(String id) {
    for (final student in _students) {
      if (student.id == id) return student;
    }
    return null;
  }

  /// Updates the active attendance filter and notifies listeners if changed.
  void setFilter(AttendanceFilter nextFilter) {
    if (_filter == nextFilter) return;
    _filter = nextFilter;
    notifyListeners();
  }

  /// Updates the active search query (by name or roll number) in real time.
  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  /// Adds a student to the roster if its [StudentModel.id] is not already present.
  void addStudent(StudentModel student) {
    if (_students.any((s) => s.id == student.id)) return;
    _students.add(student);
    notifyListeners();
  }

  /// Replaces an existing student matched by [StudentModel.id].
  void updateStudent(StudentModel updated) {
    final index = _students.indexWhere((s) => s.id == updated.id);
    if (index == -1 || _students[index] == updated) return;
    _students[index] = updated;
    notifyListeners();
  }

  /// Removes the student with [id] from the roster.
  void removeStudent(String id) {
    final initialLength = _students.length;
    _students.removeWhere((s) => s.id == id);
    if (_students.length != initialLength) {
      notifyListeners();
    }
  }

  /// Toggles the attendance status (`isPresent`) of the student with [id].
  void toggleAttendance(String id) {
    final index = _students.indexWhere((s) => s.id == id);
    if (index == -1) return;
    final current = _students[index];
    _students[index] = current.copyWith(isPresent: !current.isPresent);
    notifyListeners();
  }

  /// Sets the attendance status of the student with [id] to [isPresent].
  void setAttendance(String id, {required bool isPresent}) {
    final index = _students.indexWhere((s) => s.id == id);
    if (index == -1 || _students[index].isPresent == isPresent) return;
    _students[index] = _students[index].copyWith(isPresent: isPresent);
    notifyListeners();
  }

  /// Marks every student in the roster as present.
  void markAllPresent() => _setAllAttendance(isPresent: true);

  /// Marks every student in the roster as absent.
  void markAllAbsent() => _setAllAttendance(isPresent: false);

  /// Reloads the saved attendance roster from local storage if available.
  Future<void> loadSavedAttendance() async {
    final savedStudents = await _storageService.loadStudents();
    if (savedStudents != null) {
      _students
        ..clear()
        ..addAll(savedStudents);
    }
    _hasLoadedFromStorage = true;
    notifyListeners();
  }

  /// Persists the current attendance list locally as JSON via [StudentStorageService].
  Future<bool> saveOffline() async {
    if (_isSaving) return false;
    _isSaving = true;
    notifyListeners();

    try {
      await _storageService.saveStudents(_students);
      _lastSavedAt = DateTime.now();
      return true;
    } catch (_) {
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  void _setAllAttendance({required bool isPresent}) {
    var changed = false;
    for (var i = 0; i < _students.length; i++) {
      if (_students[i].isPresent != isPresent) {
        _students[i] = _students[i].copyWith(isPresent: isPresent);
        changed = true;
      }
    }
    if (changed) {
      notifyListeners();
    }
  }
}
