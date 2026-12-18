import '../models/visit.dart';

abstract interface class SyncEndpoint {
  Future<void> send(Visit visit);
}
