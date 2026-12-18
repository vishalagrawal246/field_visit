import '../models/visit.dart';
import 'sync_endpoint.dart';
import 'sync_exception.dart';

/// Local stand-in for an API. The first request for each visit fails once.
class FakeSyncEndpoint implements SyncEndpoint {
  final Set<String> _failedOnce = {};

  @override
  Future<void> send(Visit visit) async {
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (_failedOnce.add(visit.id)) {
      throw const SyncException('Temporary connection issue');
    }
  }
}
