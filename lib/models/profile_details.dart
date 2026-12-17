/// The details a volunteer fills in about themselves.
/// (Their name and school come from the system, not from here.)
class ProfileDetails {
  const ProfileDetails({
    this.phone = '',
    this.email = '',
    this.classes = '',
    this.subjects = '',
    this.boys = 0,
    this.girls = 0,
  });

  final String phone;
  final String email;
  final String classes;
  final String subjects;

  /// Whole-school headcount. Stored once per school; the latest save wins.
  final int boys;
  final int girls;
}