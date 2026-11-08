import 'dart:async';

import '../../models/models.dart';
import '../repositories/officer_repository.dart';

/// [OfficerRepository] with a small in-memory print queue, so the officer
/// screen can be demoed and tested offline. Advancing a job really moves it;
/// completing it removes it from the queue.
class FixtureOfficerRepository implements OfficerRepository {
  FixtureOfficerRepository();

  final _changes = StreamController<void>.broadcast();

  final List<OfficerPrintJob> _jobs = [
    OfficerPrintJob(
      requestId: 'TXN-0514',
      refCode: 'TXN-0514',
      ticketNumber: '#24-01047',
      studentName: 'Maria Santos',
      srCode: '22-01234',
      state: RequestState.inProgress,
      createdAt: DateTime(2024, 12, 16, 9, 12),
      job: const PrintJobDetail(
        fileName: 'Lab_Report_4.pdf',
        paper: 'Short Bond Paper',
        color: 'Black & White',
        quality: 'Standard',
        arrangement: 'Collated',
        copies: 1,
        total: 1.25,
      ),
    ),
    OfficerPrintJob(
      requestId: 'TXN-0516',
      refCode: 'TXN-0516',
      ticketNumber: '#24-01059',
      studentName: 'Juan Dela Cruz',
      srCode: '21-00000',
      state: RequestState.queued,
      createdAt: DateTime(2024, 12, 16, 9, 41),
      job: const PrintJobDetail(
        fileName: 'Thesis_Chapter_3.pdf',
        paper: 'Long Bond Paper',
        color: 'Black & White',
        quality: 'High Quality',
        arrangement: 'Collated',
        copies: 2,
        total: 4.50,
        pageRange: '1-12',
      ),
    ),
  ];

  @override
  Future<List<OfficerPrintJob>> printQueue() async => List.unmodifiable(_jobs);

  @override
  Future<void> advance(String requestId, RequestState to) async {
    final i = _jobs.indexWhere((j) => j.requestId == requestId);
    if (i < 0) throw const RequestException(RequestFailure.notFound);
    if (_jobs[i].state.nextPrintStep != to) throw const RequestException(RequestFailure.unknown, 'invalid_transition');
    if (to == RequestState.completed) {
      _jobs.removeAt(i);
    } else {
      _jobs[i] = _jobs[i].copyWith(state: to);
    }
    _changes.add(null);
  }

  @override
  Future<Uri> fileUrl(OfficerPrintJob job) async => Uri.parse('https://example.com/files/${job.job.fileName}');

  @override
  Stream<void> changes() => _changes.stream;
}
