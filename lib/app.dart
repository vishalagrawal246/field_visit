import 'package:flutter/material.dart';

import 'repositories/visit_repository.dart';
import 'screens/visits_page.dart';

class FieldVisitsApp extends StatelessWidget {
  const FieldVisitsApp({super.key, required this.repository});

  final VisitRepository repository;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Daybook',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xff315c48),
            surface: const Color(0xfff7f7f2),
          ),
          scaffoldBackgroundColor: const Color(0xfff7f7f2),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xfff7f7f2),
            surfaceTintColor: Colors.transparent,
          ),
          cardTheme: CardThemeData(
            color: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: const BorderSide(color: Color(0xffe9e9e1)),
            ),
          ),
        ),
        home: VisitsPage(repository: repository),
      );
}
