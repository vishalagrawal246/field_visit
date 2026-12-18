import 'package:flutter/material.dart';

import '../models/visit.dart';
import '../repositories/visit_repository.dart';
import '../utils/date_label.dart';
import '../utils/is_today.dart';
import '../widgets/empty_visits_state.dart';
import '../widgets/sync_summary_card.dart';
import '../widgets/visit_card.dart';
import 'visit_form_page.dart';

class VisitsPage extends StatefulWidget {
  const VisitsPage({super.key, required this.repository});

  final VisitRepository repository;

  @override
  State<VisitsPage> createState() => _VisitsPageState();
}

class _VisitsPageState extends State<VisitsPage> {
  List<Visit> _visits = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final visits = await widget.repository.load();
    if (!mounted) return;
    setState(() {
      _visits = visits.where((visit) => isToday(visit.visitedAt)).toList();
      _loading = false;
    });
  }

  Future<void> _newVisit() async {
    final added = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => VisitFormPage(repository: widget.repository),
      ),
    );
    if (added == true) await _refresh();
  }

  Future<void> _retry(Visit visit) async {
    await widget.repository.sync(visit.id);
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final pending = _visits.where((visit) => !visit.isSynced).length;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 22,
        title: const Text(
          'Daybook',
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -.4),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 20),
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            decoration: BoxDecoration(
              color: pending == 0
                  ? const Color(0xffe3eee6)
                  : const Color(0xffffedce),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  pending == 0 ? Icons.cloud_done : Icons.cloud_off,
                  size: 15,
                  color: pending == 0
                      ? const Color(0xff315c48)
                      : const Color(0xff9b6410),
                ),
                const SizedBox(width: 6),
                Text(
                  pending == 0 ? 'All synced' : '$pending to sync',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 100),
                children: [
                  const Text(
                    'YOUR ROUTE',
                    style: TextStyle(
                      fontSize: 11,
                      letterSpacing: 1.4,
                      color: Color(0xff73776f),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Today, ${dateLabel(DateTime.now())}',
                    style: const TextStyle(
                      fontSize: 29,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SyncSummaryCard(visits: _visits),
                  const SizedBox(height: 27),
                  Row(
                    children: [
                      const Text(
                        'VISITS',
                        style: TextStyle(
                          fontSize: 11,
                          letterSpacing: 1.3,
                          fontWeight: FontWeight.w800,
                          color: Color(0xff73776f),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${_visits.length} logged',
                        style: const TextStyle(
                          color: Color(0xff73776f),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (_visits.isEmpty)
                    const EmptyVisitsState()
                  else
                    ..._visits.map(
                      (visit) => VisitCard(
                        visit: visit,
                        onRetry: () => _retry(visit),
                      ),
                    ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _newVisit,
        backgroundColor: const Color(0xff315c48),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text(
          'Log a visit',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
