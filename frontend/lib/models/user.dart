enum UserRole { gp, patient, pharmacy, admin }

extension UserRoleX on UserRole {
  String get label => switch (this) {
        UserRole.gp => 'General Practitioner',
        UserRole.patient => 'Patient',
        UserRole.pharmacy => 'Pharmacy',
        UserRole.admin => 'Admin',
      };

  String get shortLabel => switch (this) {
        UserRole.gp => 'GP',
        UserRole.patient => 'Patient',
        UserRole.pharmacy => 'Pharmacy',
        UserRole.admin => 'Admin',
      };
}

class AppUser {
  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String? facility;
  final String? phone;

  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.facility,
    this.phone,
  });
}
