import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:student/models/student_model.dart';

/// Persists and reloads the student attendance roster using [SharedPreferences].
class StudentStorageService {
  StudentStorageService({
    Future<SharedPreferences> Function()? preferencesProvider,
  }) : _preferencesProvider =
           preferencesProvider ?? SharedPreferences.getInstance;

  static const String storageKey = 'student_attendance_list_v1';

  final Future<SharedPreferences> Function() _preferencesProvider;

  /// Loads the saved [StudentModel] list from local storage, or returns `null` if none exists.
  Future<List<StudentModel>?> loadStudents() async {
    final prefs = await _preferencesProvider();
    final raw = prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return null;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List<dynamic>) return null;
      return decoded
          .map((item) => StudentModel.fromJson(item as Map<String, dynamic>))
          .toList(growable: false);
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  /// Serializes [students] as JSON and saves them to local storage.
  Future<void> saveStudents(List<StudentModel> students) async {
    final prefs = await _preferencesProvider();
    final payload = jsonEncode(
      students.map((student) => student.toJson()).toList(growable: false),
    );
    await prefs.setString(storageKey, payload);
  }
}
