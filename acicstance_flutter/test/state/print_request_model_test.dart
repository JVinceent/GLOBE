import 'package:flutter_test/flutter_test.dart';
import 'package:acicstance_flutter/models/models.dart';

/// Pure helpers behind B3: the price preview (must match the server's
/// `submit_print_request`), ticket formatting, and status → stepper.
void main() {
  test('price preview floors the unit price at ₱0.50', () {
    const paper = PrintPaperType(name: 'Cheap', size: '', rate: 0.5);
    const draft = PrintPriceModifier(name: 'Draft', add: -0.5);
    const bw = PrintPriceModifier(name: 'B&W', add: -0.25);
    expect(quotePrintTotal(paper: paper, quality: draft, color: bw, copies: 3), 1.5);

    const legal = PrintPaperType(name: 'Legal', size: '', rate: 2.5);
    const high = PrintPriceModifier(name: 'High', add: 0.5);
    const color = PrintPriceModifier(name: 'Color', add: 0);
    expect(quotePrintTotal(paper: legal, quality: high, color: color, copies: 2), 6.0);
  });

  test('ticket numbers look like the prototype (#YY-NNNNN)', () {
    expect(formatTicketNumber(DateTime(2026, 11, 8), 12), '#26-00012');
  });

  test('status maps to the Uploaded → Queued → Printing → Ready stepper', () {
    List<QueueStageState> states(RequestState s) => [for (final st in printStages(s)) st.state];
    const d = QueueStageState.done, a = QueueStageState.active, p = QueueStageState.pending;
    expect(states(RequestState.queued), [d, a, p, p]);
    expect(states(RequestState.inProgress), [d, d, a, p]);
    expect(states(RequestState.ready), [d, d, d, a]);
    expect(states(RequestState.completed), [d, d, d, d]);
  });

  test('wire values parse, and unknown ones do not crash', () {
    expect(RequestState.parse('in_progress'), RequestState.inProgress);
    expect(RequestState.parse('something_new'), RequestState.submitted);
    expect(RequestState.queued.studentCancellable, isTrue);
    expect(RequestState.inProgress.studentCancellable, isFalse);
    expect(RequestState.ready.nextPrintStep, RequestState.completed);
    expect(RequestState.completed.nextPrintStep, isNull);
  });
}
