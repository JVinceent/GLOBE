import '../../models/models.dart';
import '../fixtures/my_requests.dart' as my_requests_fixture;
import '../fixtures/transactions.dart' as transactions_fixture;
import '../repositories/request_repository.dart';

/// [RequestRepository] over the local fixtures.
class FixtureRequestRepository implements RequestRepository {
  const FixtureRequestRepository();

  @override
  Future<QueueTicket?> activeTicket() async => transactions_fixture.queueTicket;

  @override
  Future<List<RequestStatusItem>> requestStatus() async => my_requests_fixture.requestStatusItems;

  @override
  Future<List<InProgressItem>> inProgress() async => my_requests_fixture.inProgressItems;

  @override
  Future<List<ToReceiveItem>> toReceive() async => my_requests_fixture.toReceiveItems;

  @override
  Future<List<ToRateItem>> toRate() async => my_requests_fixture.toRateItems;

  @override
  Future<List<Transaction>> history() async => transactions_fixture.allTransactions;
}
