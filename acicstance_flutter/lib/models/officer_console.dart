/// Officer console (BACKEND.md B5): what officers edit instead of opening
/// Supabase Studio — stock, slots, and (admins) members' roles.
library;

import 'user.dart';

/// An inventory item with tracked stock.
class StockItem {
  const StockItem({
    required this.id,
    required this.categoryName,
    required this.name,
    required this.available,
    this.total,
  });

  final String id;
  final String categoryName;
  final String name;
  final int available;

  /// Null = no fixed total ("12 left" rather than "12 of 20").
  final int? total;

  String get label => total == null ? '$available left' : '$available of $total';
}

/// Something slots can be added for: a category's own slots (Printing,
/// Binding) or a tutoring subject.
class SlotTarget {
  const SlotTarget({required this.categoryId, required this.label, this.itemId});

  final String categoryId;
  final String? itemId;
  final String label;
}

/// One upcoming slot.
class SlotInfo {
  const SlotInfo({
    required this.id,
    required this.label,
    required this.startsAt,
    required this.endsAt,
    required this.capacity,
    required this.booked,
  });

  final String id;

  /// "Printing Slots" or the tutoring subject.
  final String label;
  final DateTime startsAt;
  final DateTime endsAt;
  final int capacity;
  final int booked;

  /// Only an unbooked slot can be removed — nobody loses a reservation.
  bool get removable => booked == 0;
}

/// A new slot, as the officer filled it in.
class NewSlot {
  const NewSlot({required this.target, required this.startsAt, required this.minutes, required this.capacity});

  final SlotTarget target;
  final DateTime startsAt;
  final int minutes;
  final int capacity;
}

/// An event as officers edit it (B5 part 2). Labels are free text, as the
/// app shows them ("August 20, 2026", "Time TBA").
class EventDraft {
  const EventDraft({
    this.id,
    required this.badge,
    required this.name,
    required this.description,
    required this.dateLabel,
    required this.timeLabel,
    required this.location,
    this.isPublished = true,
  });

  /// Null for a new event (the repository makes one from the name).
  final String? id;
  final String badge;
  final String name;
  final String description;
  final String dateLabel;
  final String timeLabel;
  final String location;

  /// Hidden events stay in the console but students don't see them.
  final bool isPublished;
}

/// A FAQ entry as officers edit it.
class FaqDraft {
  const FaqDraft({this.id, required this.question, required this.answer, this.isPublished = true});

  final String? id;
  final String question;
  final String answer;
  final bool isPublished;
}

/// A readable, unique-enough id for a new event/FAQ row (`^[a-z0-9-]+$`).
String consoleSlug(String text) {
  final base = text.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-+|-+$'), '');
  final short = base.length > 40 ? base.substring(0, 40).replaceAll(RegExp(r'-+$'), '') : base;
  final suffix = DateTime.now().millisecondsSinceEpoch.toRadixString(36);
  return short.isEmpty ? 'item-$suffix' : '$short-$suffix';
}

/// A signed-up person, for role management (admins only).
class Member {
  const Member({required this.id, required this.name, required this.role, this.srCode});

  final String id;
  final String name;
  final String? srCode;
  final UserRole role;
}
