import '../data/visit_store.dart';
import '../models/visit.dart';
import '../services/sync_endpoint.dart';
import '../services/sync_exception.dart';

/// Saves before attempting the request, so a failed request never loses a visit.
class VisitRepository {
  VisitRepository({required this.store, required this.endpoint});

  final VisitStore store;
  final SyncEndpoint endpoint;

  Future<List<Visit>> load() => store.load();

  Future<Visit> add(Visit visit) async {
    final visits = await store.load();
    await store.save([visit, ...visits]);
    return sync(visit.id);
  }

  Future<Visit> sync(String id) async {
    final visits = await store.load();
    final index = visits.indexWhere((visit) => visit.id == id);
    if (index == -1) throw StateError('Visit $id was not found');
    final visit = visits[index];
    if (!visit.isSynced) {
      try {
        await endpoint.send(visit);
        visits[index] = visit.copyWith(isSynced: true);
        await store.save(visits);
      } on SyncException {
        // The saved copy remains pending and can be retried later.
      }
    }
    return (await store.load()).firstWhere((item) => item.id == id);
  }
}
