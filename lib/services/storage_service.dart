import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/student_model.dart';

/// Persists and restores attendance records locally using [SharedPreferences].
class StorageService {
  static const String _attendanceKey = 'hiskool_attendance_records_v1';
  static const String _lastSavedAtKey = 'hiskool_attendance_saved_at_v1';

  /// Saves the complete list of [students] as a JSON array in SharedPreferences.
  Future<bool> saveAttendance(List<StudentModel> students) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final List<Map<String, dynamic>> serialized =
          students.map((student) => student.toJson()).toList();
      final String encoded = jsonEncode(serialized);

      final bool savedRecords = await prefs.setString(_attendanceKey, encoded);
      final bool savedTimestamp = await prefs.setString(
        _lastSavedAtKey,
        DateTime.now().toIso8601String(),
      );

      return savedRecords && savedTimestamp;
    } catch (error) {
      debugPrint('StorageService.saveAttendance error: $error');
      return false;
    }
  }

  /// Loads previously saved attendance records, or returns `null` if none exist.
  Future<List<StudentModel>?> loadAttendance() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? rawJson = prefs.getString(_attendanceKey);
      if (rawJson == null || rawJson.isEmpty) {
        return null;
      }

      final dynamic decoded = jsonDecode(rawJson);
      if (decoded is! List) {
        return null;
      }

      return decoded
          .whereType<Map>()
          .map(
            (item) => StudentModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
    } catch (error) {
      debugPrint('StorageService.loadAttendance error: $error');
      return null;
    }
  }

  /// Returns the timestamp of the last successful offline save, if any.
  Future<DateTime?> getLastSavedAt() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? rawDate = prefs.getString(_lastSavedAtKey);
      if (rawDate == null || rawDate.isEmpty) {
        return null;
      }
      return DateTime.tryParse(rawDate);
    } catch (error) {
      debugPrint('StorageService.getLastSavedAt error: $error');
      return null;
    }
  }
}
