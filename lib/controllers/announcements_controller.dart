import 'package:flutter/foundation.dart';

import '../data/services.dart';
import '../models/announcement.dart';

/// Holds the volunteer's announcements so that two places can share them:
/// the Inbox screen (the list) and the bottom bar (the unread count).
class AnnouncementsController extends ChangeNotifier {
  AnnouncementsController(this.userId);

  final String userId;

  List<Announcement> _items = [];
  Set<String> _newThisVisit = {};
  bool _loading = true;
  String? _error;

  List<Announcement> get items => _items;
  bool get loading => _loading;
  String? get error => _error;

  int get unreadCount => _items.where((a) => !a.isRead).length;

  /// True for announcements that were unread when the Inbox was opened,
  /// so the list can mark them until the volunteer leaves the Inbox.
  bool isNewThisVisit(String id) => _newThisVisit.contains(id);

  /// Fetches announcements. [quiet] skips the loading spinner (for refresh).
  Future<void> load({bool quiet = false}) async {
    if (!quiet) {
      _loading = true;
      _error = null;
      notifyListeners();
    }
    try {
      _items = await announcementRepository.getAnnouncements(userId);
      _error = null;
    } catch (_) {
      if (!quiet || _items.isEmpty) {
        _error = "Couldn't load announcements.";
      }
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Called when the volunteer opens the Inbox: everything counts as read.
  Future<void> openInbox() async {
    final unread = _items.where((a) => !a.isRead).map((a) => a.id).toSet();
    if (unread.isEmpty) return;

    _newThisVisit = {..._newThisVisit, ...unread};
    _items = [for (final a in _items) a.copyWith(isRead: true)];
    notifyListeners();

    try {
      await announcementRepository.markAllRead(userId);
    } catch (_) {
      // The badge stays cleared on screen; it will sync next time.
    }
  }

  /// Called when the volunteer leaves the Inbox tab.
  void leaveInbox() {
    if (_newThisVisit.isEmpty) return;
    _newThisVisit = {};
    notifyListeners();
  }
}