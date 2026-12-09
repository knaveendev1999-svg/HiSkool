import 'package:flutter_test/flutter_test.dart';
import 'package:hiskool/models/notice_model.dart';
import 'package:hiskool/models/student_model.dart';
import 'package:hiskool/providers/attendance_provider.dart';
import 'package:hiskool/providers/role_provider.dart';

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
      final StudentModel original = StudentModel(
        id: 'STU-099',
        rollNo: 199,
        name: 'Test Student',
        guardianPhone: null,
        isPresent: false,
      );

      final StudentModel restored = StudentModel.fromJson(original.toJson());
      expect(restored.id, original.id);
      expect(restored.rollNo, original.rollNo);
      expect(restored.name, original.name);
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
      expect(provider.presentCount + provider.absentCount,
          provider.totalStudents);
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
  });

  group('NoticeModel', () {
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
