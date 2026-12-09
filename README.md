# HiSkool – Teacher Attendance Management System

A complete, modular Material 3 Flutter application implementing:

1. **Task 1 – Teacher Attendance Management**
   - Null-safe `StudentModel` with 8 dummy students (including `null` `guardianPhone` cases handled as `"Phone Not Updated"`).
   - `Provider` state management (`AttendanceProvider`) for live Total, Present, and Absent counts and per-student toggles.
   - Responsive UI (`LayoutBuilder`): single-column `ListView` on mobile (`< 600px`) and multi-column `GridView` on tablet/desktop (`>= 600px`).
   - Real-time search by student name or roll number using a properly disposed `TextEditingController` without resetting attendance status.

2. **Task 2 – REST API Integration & Offline Persistence**
   - `NoticesScreen` fetching from `https://jsonplaceholder.typicode.com/posts` using `http` with Loading (`CircularProgressIndicator`), Success, and Error + Retry states.
   - Offline attendance persistence using `SharedPreferences` + JSON serialization (`Save Offline` button + automatic restoration on app startup).
   - `Sync to Server` button filtering only Absent students, printing a formatted JSON payload to the Debug Console, and showing a `SnackBar` with the count of absent students included.

3. **Task 3 – Role-Based Navigation Guard & Clean Architecture**
   - Role Switcher (`Teacher` / `School Admin`) in the `HomeScreen` `AppBar` and `Drawer`.
   - Protected `/defaulters` route (`DefaultersReportScreen`) guarded via `GoRouter` `redirect`.
   - `Teacher` role is blocked and redirected with `"Access Denied: Admin Privileges Required"`.
   - `School Admin` role is granted access to `DefaultersReportScreen`.

## Project Structure

```text
lib/
  models/
    student_model.dart
    notice_model.dart
  services/
    api_service.dart
    storage_service.dart
  providers/
    attendance_provider.dart
    role_provider.dart
    notice_provider.dart
  screens/
    home_screen.dart
    attendance_screen.dart
    notices_screen.dart
    defaulters_screen.dart
  widgets/
    student_card.dart
    attendance_summary.dart
  routes/
    app_router.dart
  main.dart
```

## Setup & Run Commands

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```
