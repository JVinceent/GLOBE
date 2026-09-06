/// In-app notifications, surfaced via the Home top-strip bell icon.
library;

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.timeAgo,
    this.read = false,
  });

  final String id;
  final String title;
  final String body;
  final String timeAgo;
  final bool read;

  AppNotification copyWith({bool? read}) => AppNotification(
        id: id,
        title: title,
        body: body,
        timeAgo: timeAgo,
        read: read ?? this.read,
      );
}