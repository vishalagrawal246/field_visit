import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

enum VisitOutcome { sale, followUp, noAnswer, notInterested }

extension VisitOutcomeLabel on VisitOutcome {
  String get label => switch (this) {
    VisitOutcome.sale => 'Sale made',
    VisitOutcome.followUp => 'Follow-up needed',
    VisitOutcome.noAnswer => 'No answer',
    VisitOutcome.notInterested => 'Not interested',
  };
}

class Visit {
  const Visit({
    required this.id,
    required this.shopName,
    required this.outcome,
    required this.note,
    required this.visitedAt,
    this.isSynced = false,
  });

  final String id;
  final String shopName;
  final VisitOutcome outcome;
  final String note;
  final DateTime visitedAt;
  final bool isSynced;

  Visit copyWith({bool? isSynced}) => Visit(
    id: id,
    shopName: shopName,
    outcome: outcome,
    note: note,
    visitedAt: visitedAt,
    isSynced: isSynced ?? this.isSynced,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'shopName': shopName,
    'outcome': outcome.name,
    'note': note,
    'visitedAt': visitedAt.toIso8601String(),
    'isSynced': isSynced,
  };

  factory Visit.fromJson(Map<String, dynamic> json) => Visit(
    id: json['id'] as String,
    shopName: json['shopName'] as String,
    outcome: VisitOutcome.values.byName(json['outcome'] as String),
    note: json['note'] as String? ?? '',
    visitedAt: DateTime.parse(json['visitedAt'] as String),
    isSynced: json['isSynced'] as bool? ?? false,
  );
}

abstract interface class VisitStore {
  Future<List<Visit>> load();
  Future<void> save(List<Visit> visits);
}

class SharedPreferencesVisitStore implements VisitStore {
  SharedPreferencesVisitStore(this.preferences);
  static const _key = 'field_visits';
  final SharedPreferences preferences;

  @override
  Future<List<Visit>> load() async {
    final encoded = preferences.getString(_key);
    if (encoded == null) return [];
    final values = jsonDecode(encoded) as List<dynamic>;
    return values
        .map((value) => Visit.fromJson(value as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> save(List<Visit> visits) async {
    await preferences.setString(
      _key,
      jsonEncode(visits.map((visit) => visit.toJson()).toList()),
    );
  }
}

abstract interface class SyncEndpoint {
  Future<void> send(Visit visit);
}

/// Local stand-in for an API. Every first request fails once, then succeeds.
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

class SyncException implements Exception {
  const SyncException(this.message);
  final String message;
  @override
  String toString() => message;
}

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

bool isToday(DateTime date, [DateTime? now]) {
  final today = now ?? DateTime.now();
  return date.year == today.year &&
      date.month == today.month &&
      date.day == today.day;
}
