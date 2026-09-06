import '../../models/models.dart';

/// Seed notifications for the Home top-strip bell. Prototype-only data,
/// same pattern as every other fixture in this folder — no backend yet.
final List<AppNotification> notifications = [
  const AppNotification(
    id: 'printing-ready',
    title: 'Printing request ready',
    body: 'Your thesis pages are ready for pickup at the aCICStance Corner.',
    timeAgo: '2h ago',
  ),
  const AppNotification(
    id: 'points-earned',
    title: 'You earned 50 pts',
    body: 'Thanks for completing your Free Printing request — points added to your balance.',
    timeAgo: '5h ago',
  ),
  const AppNotification(
    id: 'class-suspension',
    title: 'Class suspension update',
    body: 'Check the latest announcement under Check This Out on Home.',
    timeAgo: '1d ago',
  ),
];