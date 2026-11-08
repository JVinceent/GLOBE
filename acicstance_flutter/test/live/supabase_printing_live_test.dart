@Tags(['live'])
library;

import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:acicstance_flutter/data/supabase/supabase_officer_repository.dart';
import 'package:acicstance_flutter/data/supabase/supabase_points_repository.dart';
import 'package:acicstance_flutter/data/supabase/supabase_request_repository.dart';
import 'package:acicstance_flutter/models/models.dart';

/// B3 exit check against a real Supabase stack (LOCAL Docker only â€” it
/// creates users): a student uploads and submits, an officer opens the file
/// and works the job through, the student's screens move live, and +5 points
/// land on completion. Skipped unless configured, like supabase_catalog:
///
///   SUPABASE_URL=http://127.0.0.1:54321 SUPABASE_PUBLISHABLE_KEY=... \
///   SUPABASE_SERVICE_KEY=... flutter test test/live
///
/// SUPABASE_SERVICE_KEY only promotes the test officer â€” never commit it.
void main() {
  final env = Platform.environment;
  final url = env['SUPABASE_URL'];
  final key = env['SUPABASE_PUBLISHABLE_KEY'];
  final serviceKey = env['SUPABASE_SERVICE_KEY'];
  final skip = (url == null || key == null || serviceKey == null)
      ? 'set SUPABASE_URL + SUPABASE_PUBLISHABLE_KEY + SUPABASE_SERVICE_KEY to run'
      : false;

  late SupabaseClient student;
  late SupabaseClient officer;
  late SupabaseRequestRepository requests;
  late SupabaseOfficerRepository desk;
  late SupabasePointsRepository points;

  final run = Random().nextInt(900000) + 100000;

  Future<SupabaseClient> signUp(String sr, String name) async {
    final client = SupabaseClient(url!, key!, authOptions: const AuthClientOptions(autoRefreshToken: false, authFlowType: AuthFlowType.implicit));
    final res = await client.auth.signUp(
      email: '$sr@g.batstate-u.edu.ph',
      password: 'live-test-password',
      data: {'full_name': name, 'sr_code': sr, 'privacy_consent_version': 'live-test'},
    );
    expect(res.session, isNotNull, reason: 'local stack must have email confirmation off');
    return client;
  }

  setUpAll(() async {
    if (skip != false) return;
    student = await signUp('lt-$run', 'Live Student');
    officer = await signUp('lo-$run', 'Live Officer');
    await SupabaseClient(url!, serviceKey!)
        .from('profiles')
        .update({'role': 'officer'})
        .eq('id', officer.auth.currentUser!.id);
    requests = SupabaseRequestRepository(student);
    desk = SupabaseOfficerRepository(officer);
    points = SupabasePointsRepository(student);
  });

  PrintSubmission submission({int copies = 2}) => PrintSubmission(
    file: PrintFile(name: 'Live Test (draft).pdf', bytes: Uint8List.fromList('%PDF-1.4 live test'.codeUnits)),
    paper: 'Legal',
    color: 'Color',
    quality: 'High Quality',
    arrangement: 'Grouped',
    copies: copies,
  );

  test('submit â†’ officer works it through â†’ student sees it live â†’ +5 points', () async {
    final receipt = await requests.submitPrint(submission());
    expect(receipt.total, 6.0); // Legal 2.50 + High Quality 0.50, Ã— 2
    expect(receipt.ticketNumber, matches(RegExp(r'^#\d{2}-\d{5}$')));

    final ticket = await requests.activeTicket();
    expect(ticket?.requestId, receipt.requestId);
    expect(ticket?.canCancel, isTrue);
    final detail = await requests.request(receipt.requestId);
    expect(detail?.print?.fileName, 'Live Test (draft).pdf');
    expect(detail?.state, RequestState.queued);

    // Officer sees it with the student's name and can open the file.
    final job = (await desk.printQueue()).firstWhere((j) => j.requestId == receipt.requestId);
    expect(job.studentName, 'Live Student');
    final link = await desk.fileUrl(job);
    final download = await HttpClient().getUrl(link).then((r) => r.close());
    expect(download.statusCode, 200);

    // The student's screens hear the officer's change live.
    final moved = Completer<void>();
    final sub = requests.changes().listen((_) {
      if (!moved.isCompleted) moved.complete();
    });
    try {
      await Future<void>.delayed(const Duration(seconds: 5)); // let the channel join
      await desk.advance(receipt.requestId, RequestState.inProgress);
      await moved.future.timeout(const Duration(seconds: 10));
    } finally {
      await sub.cancel();
    }
    expect((await requests.request(receipt.requestId))?.state, RequestState.inProgress);
    expect((await requests.activeTicket())?.canCancel, isFalse);

    await desk.advance(receipt.requestId, RequestState.ready);
    expect((await requests.toReceive()).map((r) => r.txnId), contains(receipt.refCode));
    await desk.advance(receipt.requestId, RequestState.completed);

    final summary = await points.summary();
    expect(summary.balance, 5);
    expect(summary.completedRequests, 1);
    expect((await points.history()).first.name, 'Free Printing completed');
    expect((await requests.history()).first.pts, '5 pts');
    expect((await requests.toRate()).map((r) => r.txnId), contains(receipt.refCode));
  }, skip: skip, timeout: const Timeout(Duration(minutes: 1)));

  test('a student can cancel while queued; steps cannot be skipped', () async {
    final receipt = await requests.submitPrint(submission(copies: 1));
    await expectLater(
      desk.advance(receipt.requestId, RequestState.completed),
      throwsA(isA<RequestException>()),
    );
    await requests.cancel(receipt.requestId);
    expect((await requests.request(receipt.requestId))?.state, RequestState.cancelled);
    await expectLater(
      requests.cancel(receipt.requestId),
      throwsA(isA<RequestException>().having((e) => e.failure, 'failure', RequestFailure.notCancellable)),
    );
  }, skip: skip);

  test('students cannot use the officer actions', () async {
    final receipt = await requests.submitPrint(submission(copies: 1));
    await expectLater(
      SupabaseOfficerRepository(student).advance(receipt.requestId, RequestState.inProgress),
      throwsA(isA<RequestException>().having((e) => e.failure, 'failure', RequestFailure.notAllowed)),
    );
    await requests.cancel(receipt.requestId);
  }, skip: skip);
}
