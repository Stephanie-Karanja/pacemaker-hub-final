import '../models/app_user.dart';

/// The account that just signed in. Repositories that need the sender
/// (announcements) read it from here.
class AppSession {
  AppUser? current;
}

final appSession = AppSession();
