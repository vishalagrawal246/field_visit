import 'package:flutter_test/flutter_test.dart';

import 'package:field_visits/data/visit_store.dart';
import 'package:field_visits/models/visit.dart';
import 'package:field_visits/repositories/visit_repository.dart';
import 'package:field_visits/services/sync_endpoint.dart';
import 'package:field_visits/services/sync_exception.dart';
import 'package:field_visits/utils/is_today.dart';

class MemoryVisitStore implements VisitStore {
  List<Visit> visits = [];

  @override
  Future<List<Visit>> load() async => List.of(visits);

  @override
  Future<void> save(List<Visit> visits) async {
    this.visits = List.of(visits);
  }
}

class FlakyEndpoint implements SyncEndpoint {
  int attempts = 0;

  @override
  Future<void> send(Visit visit) async {
    attempts++;
    if (attempts == 1) throw const SyncException('offline');
  }
}

Visit sampleVisit() => Visit(
  id: 'visit-1',
  shopName: 'Greenleaf Grocers',
  outcome: VisitOutcome.followUp,
  note: 'Call next week',
  visitedAt: DateTime(2026, 12, 18, 10),
);

void main() {
  test('keeps failed visit locally and retry marks it synced', () async {
    final store = MemoryVisitStore();
    final endpoint = FlakyEndpoint();
    final repository = VisitRepository(store: store, endpoint: endpoint);

    final afterFirstAttempt = await repository.add(sampleVisit());
    expect(afterFirstAttempt.isSynced, isFalse);
    expect((await repository.load()).single.shopName, 'Greenleaf Grocers');

    final afterRetry = await repository.sync('visit-1');
    expect(endpoint.attempts, 2);
    expect(afterRetry.isSynced, isTrue);
    expect((await repository.load()).single.isSynced, isTrue);
  });

  test('today filter compares local calendar dates', () {
    expect(
      isToday(DateTime(2026, 12, 18, 0), DateTime(2026, 12, 18, 23)),
      isTrue,
    );
    expect(
      isToday(DateTime(2026, 12, 17, 23), DateTime(2026, 12, 18, 0)),
      isFalse,
    );
  });
}
