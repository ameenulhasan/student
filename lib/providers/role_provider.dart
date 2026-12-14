import 'package:flutter/foundation.dart';

/// Active application roles used by the route guard.
enum UserRole {
  teacher('Teacher'),
  schoolAdmin('School Admin');

  const UserRole(this.label);

  /// Human-readable role label displayed in the UI.
  final String label;
}

/// Manages the active [UserRole] for role-based navigation guards.
class RoleProvider extends ChangeNotifier {
  RoleProvider({UserRole initialRole = UserRole.teacher}) : _role = initialRole;

  UserRole _role;

  /// Currently selected role.
  UserRole get role => _role;

  /// Whether the active role has school administrator privileges.
  bool get isSchoolAdmin => _role == UserRole.schoolAdmin;

  /// Switches the active role and notifies router/UI listeners.
  void setRole(UserRole nextRole) {
    if (_role == nextRole) return;
    _role = nextRole;
    notifyListeners();
  }

  /// Toggles between [UserRole.teacher] and [UserRole.schoolAdmin].
  void toggleRole() {
    setRole(isSchoolAdmin ? UserRole.teacher : UserRole.schoolAdmin);
  }
}
