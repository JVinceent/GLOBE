import 'package:flutter/foundation.dart';
import '../data/fixture_data/notifications.dart' as notifications_fixture;
import '../models/models.dart';

/// Backs the Home top-strip bell icon's unread badge. Mirrors [ToastStore]'s
/// "kept intentionally dumb" approach — one in-memory list seeded from the
/// fixture, no backend yet.
class NotificationsStore extends ChangeNotifier {
  List<AppNotification> _items = List.of(notifications_fixture.notifications);
  List<AppNotification> get items => List.unmodifiable(_items);

  int get unreadCount => _items.where((n) => !n.read).length;

  void markAllRead() {
    if (unreadCount == 0) return;
    _items = [for (final n in _items) n.copyWith(read: true)];
    notifyListeners();
  }

  void markRead(String id) {
    final target = _items.firstWhere((n) => n.id == id, orElse: () => _items.first);
    if (target.read) return;
    _items = [for (final n in _items) n.id == id ? n.copyWith(read: true) : n];
    notifyListeners();
  }
}