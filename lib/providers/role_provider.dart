import 'package:flutter/foundation.dart';

/// Supported user roles for role-based navigation and access control.
enum UserRole {
  teacher('Teacher'),
  schoolAdmin('School Admin');

  final String label;
  const UserRole(this.label);
}

/// Manages the active user role in HiSkool.
class RoleProvider extends ChangeNotifier {
  UserRole _currentRole = UserRole.teacher;

  /// Currently selected application role.
  UserRole get currentRole => _currentRole;

  /// Whether the active user has School Admin privileges.
  bool get isAdmin => _currentRole == UserRole.schoolAdmin;

  /// Switches the active role to [role] and notifies listeners (e.g. GoRouter).
  void setRole(UserRole role) {
    if (_currentRole == role) {
      return;
    }
    _currentRole = role;
    notifyListeners();
  }
}
