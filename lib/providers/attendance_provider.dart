import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/student_model.dart';
import '../services/storage_service.dart';

/// Manages student attendance state, search filtering, offline persistence,
/// and absent-student sync payload generation.
class AttendanceProvider extends ChangeNotifier {
  final StorageService _storageService;

  List<StudentModel> _students = StudentModel.dummyStudents();
  String _searchQuery = '';
  bool _isSaving = false;
  bool _isInitialized = false;
  DateTime? _lastSavedAt;

  AttendanceProvider({StorageService? storageService})
      : _storageService = storageService ?? StorageService();

  /// All students in the class.
  List<StudentModel> get students => List.unmodifiable(_students);

  /// Students filtered in real time by name or roll number.
  List<StudentModel> get filteredStudents {
    final String query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return List.unmodifiable(_students);
    }

    return _students.where((student) {
      final bool matchesName = student.name.toLowerCase().contains(query);
      final bool matchesRoll = student.rollNo.toString().contains(query);
      return matchesName || matchesRoll;
    }).toList(growable: false);
  }

  /// Current search query string.
  String get searchQuery => _searchQuery;

  /// Total number of enrolled students.
  int get totalStudents => _students.length;

  /// Number of students currently marked Present.
  int get presentCount => _students.where((s) => s.isPresent).length;

  /// Number of students currently marked Absent.
  int get absentCount => _students.where((s) => !s.isPresent).length;

  /// List of students currently marked Absent (used for sync & defaulters).
  List<StudentModel> get absentStudents =>
      _students.where((s) => !s.isPresent).toList(growable: false);

  /// Whether an offline save operation is currently in progress.
  bool get isSaving => _isSaving;

  /// Whether initial restoration from local storage has completed.
  bool get isInitialized => _isInitialized;

  /// Timestamp of the last successful offline save, if any.
  DateTime? get lastSavedAt => _lastSavedAt;

  /// Restores saved attendance records from local storage on app startup.
  Future<void> initialize() async {
    final List<StudentModel>? savedStudents =
        await _storageService.loadAttendance();
    if (savedStudents != null && savedStudents.isNotEmpty) {
      _students = savedStudents;
    }
    _lastSavedAt = await _storageService.getLastSavedAt();
    _isInitialized = true;
    notifyListeners();
  }

  /// Toggles Present/Absent status for the student with [studentId].
  void toggleAttendance(String studentId) {
    final int index = _students.indexWhere((s) => s.id == studentId);
    if (index == -1) {
      return;
    }

    _students[index] = _students[index].copyWith(
      isPresent: !_students[index].isPresent,
    );
    notifyListeners();
  }

  /// Updates the real-time search query without altering attendance statuses.
  void setSearchQuery(String query) {
    if (_searchQuery == query) {
      return;
    }
    _searchQuery = query;
    notifyListeners();
  }

  /// Persists the complete attendance list to local storage.
  Future<bool> saveAttendanceOffline() async {
    _isSaving = true;
    notifyListeners();

    final bool success = await _storageService.saveAttendance(_students);
    if (success) {
      _lastSavedAt = DateTime.now();
    }

    _isSaving = false;
    notifyListeners();
    return success;
  }

  /// Builds the JSON payload containing only Absent students (excluding Present).
  Map<String, dynamic> buildSyncPayload() {
    final List<StudentModel> absentees = absentStudents;
    return {
      'attendanceDate': DateTime.now().toIso8601String(),
      'absentCount': absentees.length,
      'absentStudents': absentees.map((s) => s.toSyncJson()).toList(),
    };
  }

  /// Builds a JSON payload containing only Absent students, prints it neatly
  /// to the Debug Console, and returns the count of absent students included.
  int syncAbsentStudentsToConsole() {
    final Map<String, dynamic> payload = buildSyncPayload();
    final int count = payload['absentCount'] as int;

    const JsonEncoder encoder = JsonEncoder.withIndent('  ');
    debugPrint('=== HiSkool Attendance Sync Payload ===');
    debugPrint(encoder.convert(payload));
    debugPrint('=======================================');

    return count;
  }
}
