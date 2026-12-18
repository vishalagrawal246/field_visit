import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/visit.dart';
import 'visit_store.dart';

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
