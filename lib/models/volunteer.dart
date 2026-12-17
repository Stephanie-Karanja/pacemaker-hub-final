/// A volunteer as a coordinator sees them.
class Volunteer {
  const Volunteer({
    required this.id,
    required this.name,
    required this.cohort,
    required this.schoolName,
    this.email = '',
    this.phone = '',
    this.classes = '',
    this.subjects = '',
    this.isActive = true,
  });

  final String id;
  final String name;
  final String email;
  final bool isActive;

  /// 1 or 2. Set when the volunteer's account is created.
  final int cohort;
  final String schoolName;

  /// Filled in by the volunteer on their own Profile (may be empty).
  final String phone;
  final String classes;
  final String subjects;
}

/// What a coordinator fills in on the New Volunteer screen.
class NewVolunteer {
  const NewVolunteer({
    required this.name,
    required this.email,
    required this.phone,
    required this.schoolName,
    required this.cohort,
    required this.temporaryPassword,
  });

  final String name;
  final String email;
  final String phone;
  final String schoolName;
  final int cohort;
  final String temporaryPassword;
}