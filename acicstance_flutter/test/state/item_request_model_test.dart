import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/models/models.dart';

/// B4 item-request rules on the client side: the desk's next step (mirrors
/// `advance_request`), the student's stepper, and the copy for failures.
void main() {
  OfficerItemRequest request(RequestState state, {bool loan = false}) => OfficerItemRequest(
    requestId: 'r',
    refCode: 'TXN-0001',
    studentName: 'Ana',
    categoryName: 'X',
    state: state,
    createdAt: DateTime(2026),
    items: [RequestItemLine(name: 'Thing', qty: 1, loan: loan)],
  );

  test('given items: new → ready → completed', () {
    expect(request(RequestState.submitted).nextStep, RequestState.ready);
    expect(request(RequestState.ready).nextStep, RequestState.completed);
    expect(request(RequestState.inProgress).nextStep, isNull);
  });

  test('borrowed items: new → ready → on loan → returned', () {
    expect(request(RequestState.submitted, loan: true).nextStep, RequestState.ready);
    expect(request(RequestState.ready, loan: true).nextStep, RequestState.inProgress);
    expect(request(RequestState.inProgress, loan: true).nextStep, RequestState.completed);
  });

  test('in_progress reads "On loan" for borrows only', () {
    expect(RequestState.inProgress.labelFor(loan: true), 'On loan');
    expect(RequestState.inProgress.labelFor(), 'Printing');
    expect(RequestState.ready.labelFor(loan: true), 'Ready for pickup');
  });

  test('item steppers', () {
    List<String> active(List<QueueStage> s) => [for (final x in s) if (x.state == QueueStageState.active) x.label];
    expect(itemStages(RequestState.submitted, loan: false).map((s) => s.label), ['Requested', 'Ready', 'Picked up']);
    expect(active(itemStages(RequestState.ready, loan: false)), ['Ready']);
    expect(active(itemStages(RequestState.inProgress, loan: true)), ['On loan']);
    expect(active(itemStages(RequestState.completed, loan: true)), isEmpty, reason: 'all done');
  });

  test('out-of-stock copy names the item when the server says which', () {
    expect(const RequestException(RequestFailure.outOfStock, 'Extra Bag').message,
        'Sorry — Extra Bag just ran out. Remove it and try again.');
    expect(const RequestException(RequestFailure.outOfStock).message, contains('an item just ran out'));
  });
}
