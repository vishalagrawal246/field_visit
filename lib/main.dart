import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'data/shared_preferences_visit_store.dart';
import 'repositories/visit_repository.dart';
import 'services/fake_sync_endpoint.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  final repository = VisitRepository(
    store: SharedPreferencesVisitStore(preferences),
    endpoint: FakeSyncEndpoint(),
  );
  runApp(FieldVisitsApp(repository: repository));
}
