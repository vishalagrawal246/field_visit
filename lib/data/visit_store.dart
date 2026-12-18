import '../models/visit.dart';

abstract interface class VisitStore {
  Future<List<Visit>> load();
  Future<void> save(List<Visit> visits);
}
