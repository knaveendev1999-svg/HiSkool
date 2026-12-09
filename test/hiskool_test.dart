import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hiskool/models/notice_model.dart';
import 'package:hiskool/models/student_model.dart';
import 'package:hiskool/providers/attendance_provider.dart';
import 'package:hiskool/providers/notice_provider.dart';
import 'package:hiskool/providers/role_provider.dart';
import 'package:hiskool/services/api_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('StudentModel', () {
    test('dummy dataset has at least 5 students and at least 2 null phones', () {
      final List<StudentModel> students = StudentModel.dummyStudents();
      expect(students.length, greaterThanOrEqualTo(5));

      final int nullPhoneCount =
          students.where((s) => s.guardianPhone == null).length;
      expect(nullPhoneCount, greaterThanOrEqualTo(2));
    });

    test('serializes and deserializes preserving null guardianPhone', () {
      const StudentModel original = StudentModel(
        id: 'STU-099',
        rollNo: 199,
        name: 'Test Student',
        guardianPhone: null,
        isPresent: false,
      );

      final StudentModel restored = StudentModel.fromJson(original.toJson());
      expect(restored, equals(original));
      expect(restored.guardianPhone, isNull);
      expect(restored.isPresent, isFalse);
    });
  });

  group('AttendanceProvider', () {
    test('toggles attendance and updates summary counts immediately', () {
      final AttendanceProvider provider = AttendanceProvider();
      final int initialPresent = provider.presentCount;
      final StudentModel first = provider.students.first;

      provider.toggleAttendance(first.id);

      final int expectedPresent =
          first.isPresent ? initialPresent - 1 : initialPresent + 1;
      expect(provider.presentCount, expectedPresent);
      expect(
        provider.presentCount + provider.absentCount,
        provider.totalStudents,
      );
    });

    test('search filters by name or rollNo without modifying attendance', () {
      final AttendanceProvider provider = AttendanceProvider();
      final StudentModel target = provider.students.first;
      final bool initialStatus = target.isPresent;

      provider.setSearchQuery(target.rollNo.toString());
      expect(provider.filteredStudents.length, 1);
      expect(provider.filteredStudents.first.id, target.id);

      provider.toggleAttendance(target.id);
      provider.setSearchQuery('');

      final StudentModel afterSearch =
          provider.students.firstWhere((s) => s.id == target.id);
      expect(afterSearch.isPresent, !initialStatus);
    });

    test('buildSyncPayload includes only absent students', () {
      final AttendanceProvider provider = AttendanceProvider();
      final Map<String, dynamic> payload = provider.buildSyncPayload();

      expect(payload['attendanceDate'], isA<String>());
      expect(payload['absentCount'], provider.absentCount);

      final List<dynamic> absentList =
          payload['absentStudents'] as List<dynamic>;
      expect(absentList.length, provider.absentCount);

      for (final dynamic item in absentList) {
        final Map<String, dynamic> entry = item as Map<String, dynamic>;
        expect(entry.containsKey('id'), isTrue);
        expect(entry.containsKey('name'), isTrue);
        expect(entry.containsKey('rollNo'), isTrue);
      }
    });

    test('persists and restores attendance via SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({});

      final AttendanceProvider writer = AttendanceProvider();
      final String firstId = writer.students.first.id;
      final bool originalStatus = writer.students.first.isPresent;

      writer.toggleAttendance(firstId);
      final bool saved = await writer.saveAttendanceOffline();
      expect(saved, isTrue);

      final AttendanceProvider reader = AttendanceProvider();
      await reader.initialize();

      final StudentModel restored =
          reader.students.firstWhere((s) => s.id == firstId);
      expect(restored.isPresent, !originalStatus);
    });
  });

  group('NoticeModel & NoticeProvider', () {
    test('parses valid JSON safely', () {
      final NoticeModel notice = NoticeModel.fromJson({
        'id': 1,
        'title': 'School Holiday',
        'body': 'School remains closed on Friday.',
      });
      expect(notice.id, 1);
      expect(notice.title, 'School Holiday');
    });

    test('throws FormatException when title is missing', () {
      expect(
        () => NoticeModel.fromJson({'id': 1, 'title': '', 'body': 'Body'}),
        throwsFormatException,
      );
    });

    test('transitions through error and retry to success', () async {
      bool shouldFail = true;
      final MockClient mockClient = MockClient((http.Request request) async {
        if (shouldFail) {
          return http.Response('Server Error', 500);
        }
        return http.Response(
          jsonEncode([
            {'id': 1, 'title': 'PTA Meeting', 'body': 'Scheduled at 10 AM.'},
          ]),
          200,
        );
      });

      final NoticeProvider provider = NoticeProvider(
        apiService: ApiService(client: mockClient),
      );

      await provider.fetchNotices();
      expect(provider.state, NoticeLoadState.error);
      expect(provider.errorMessage, isNotEmpty);

      shouldFail = false;
      await provider.retry();
      expect(provider.state, NoticeLoadState.success);
      expect(provider.notices.length, 1);
      expect(provider.notices.first.title, 'PTA Meeting');

      provider.dispose();
    });
  });

  group('RoleProvider', () {
    test('defaults to teacher and switches to schoolAdmin', () {
      final RoleProvider roleProvider = RoleProvider();
      expect(roleProvider.currentRole, UserRole.teacher);
      expect(roleProvider.isAdmin, isFalse);

      roleProvider.setRole(UserRole.schoolAdmin);
      expect(roleProvider.currentRole, UserRole.schoolAdmin);
      expect(roleProvider.isAdmin, isTrue);
    });
  });
}
