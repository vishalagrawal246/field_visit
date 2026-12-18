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
