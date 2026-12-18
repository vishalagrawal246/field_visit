import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'visits.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  runApp(
    FieldVisitsApp(
      repository: VisitRepository(
        store: SharedPreferencesVisitStore(preferences),
        endpoint: FakeSyncEndpoint(),
      ),
    ),
  );
}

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
                    'Today, ${_dateLabel(DateTime.now())}',
                    style: const TextStyle(
                      fontSize: 29,
                      height: 1.15,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _SummaryCard(visits: _visits),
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
                    const _EmptyState()
                  else
                    ..._visits.map(
                      (visit) => _VisitCard(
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

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.visits});
  final List<Visit> visits;
  @override
  Widget build(BuildContext context) {
    final synced = visits.where((visit) => visit.isSynced).length;
    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: const Color(0xff315c48),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'A good day starts\none stop at a time.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    height: 1.18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -.3,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  '$synced of ${visits.length} visits synced',
                  style: const TextStyle(
                    color: Color(0xffd0e1d5),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 57,
            height: 57,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.storefront_outlined,
              color: Colors.white,
              size: 29,
            ),
          ),
        ],
      ),
    );
  }
}

class _VisitCard extends StatelessWidget {
  const _VisitCard({required this.visit, required this.onRetry});
  final Visit visit;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) {
    final time = TimeOfDay.fromDateTime(visit.visitedAt).format(context);
    final color = visit.isSynced
        ? const Color(0xff315c48)
        : const Color(0xffa36408);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(15, 14, 13, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0xffedf2ed),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(
                Icons.storefront_outlined,
                color: Color(0xff315c48),
                size: 21,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          visit.shopName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      Text(
                        time,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xff7b7f78),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    visit.outcome.label,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xff535a53),
                    ),
                  ),
                  if (visit.note.isNotEmpty) ...[
                    const SizedBox(height: 7),
                    Text(
                      visit.note,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xff7b7f78),
                      ),
                    ),
                  ],
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      Icon(
                        visit.isSynced ? Icons.cloud_done : Icons.cloud_off,
                        size: 14,
                        color: color,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          visit.isSynced
                              ? 'Synced'
                              : 'Saved on phone · Waiting to sync',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            color: color,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (!visit.isSynced) ...[
                        const Spacer(),
                        InkWell(
                          onTap: onRetry,
                          borderRadius: BorderRadius.circular(8),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 3,
                            ),
                            child: Text(
                              'Retry',
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(0xff315c48),
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 24),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xffe9e9e1)),
    ),
    child: const Column(
      children: [
        Icon(Icons.route_outlined, color: Color(0xff718779), size: 32),
        SizedBox(height: 10),
        Text(
          'No stops logged yet',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
        SizedBox(height: 4),
        Text(
          'Your visits will show up here, even offline.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12, color: Color(0xff73776f)),
        ),
      ],
    ),
  );
}

class VisitFormPage extends StatefulWidget {
  const VisitFormPage({super.key, required this.repository});
  final VisitRepository repository;
  @override
  State<VisitFormPage> createState() => _VisitFormPageState();
}

class _VisitFormPageState extends State<VisitFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _shopController = TextEditingController();
  final _noteController = TextEditingController();
  VisitOutcome _outcome = VisitOutcome.followUp;
  bool _saving = false;

  @override
  void dispose() {
    _shopController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);
    final now = DateTime.now();
    final visit = Visit(
      id: '${now.microsecondsSinceEpoch}',
      shopName: _shopController.text.trim(),
      outcome: _outcome,
      note: _noteController.text.trim(),
      visitedAt: now,
    );
    await widget.repository.add(visit);
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: IconButton(
        onPressed: () => Navigator.pop(context),
        icon: const Icon(Icons.arrow_back),
      ),
      title: const Text(
        'New visit',
        style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -.3),
      ),
    ),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(22, 10, 22, 28),
        children: [
          const Text(
            'Make a quick note.',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: -.8,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'It’s saved on this phone as soon as you log it.',
            style: TextStyle(color: Color(0xff73776f), fontSize: 14),
          ),
          const SizedBox(height: 29),
          const _FieldLabel('SHOP NAME'),
          const SizedBox(height: 8),
          TextFormField(
            controller: _shopController,
            textCapitalization: TextCapitalization.words,
            decoration: _inputDecoration(
              'e.g. Greenleaf Grocers',
              Icons.storefront_outlined,
            ),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Enter the shop name'
                : null,
          ),
          const SizedBox(height: 22),
          const _FieldLabel('OUTCOME'),
          const SizedBox(height: 8),
          DropdownButtonFormField<VisitOutcome>(
            initialValue: _outcome,
            decoration: _inputDecoration('', Icons.check_circle_outline),
            items: VisitOutcome.values
                .map(
                  (outcome) => DropdownMenuItem(
                    value: outcome,
                    child: Text(outcome.label),
                  ),
                )
                .toList(),
            onChanged: (value) => setState(() => _outcome = value!),
          ),
          const SizedBox(height: 22),
          const _FieldLabel('NOTE · OPTIONAL'),
          const SizedBox(height: 8),
          TextFormField(
            controller: _noteController,
            minLines: 3,
            maxLines: 5,
            textCapitalization: TextCapitalization.sentences,
            decoration: _inputDecoration(
              'Anything to remember for next time?',
              Icons.notes_outlined,
            ),
          ),
          const SizedBox(height: 30),
          FilledButton.icon(
            onPressed: _saving ? null : _save,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xff315c48),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(13),
              ),
            ),
            icon: _saving
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.check),
            label: Text(
              _saving ? 'Saving visit…' : 'Save visit',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    ),
  );
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.label);
  final String label;
  @override
  Widget build(BuildContext context) => Text(
    label,
    style: const TextStyle(
      fontSize: 11,
      letterSpacing: 1.1,
      fontWeight: FontWeight.w800,
      color: Color(0xff626a62),
    ),
  );
}

InputDecoration _inputDecoration(String hint, IconData icon) => InputDecoration(
  hintText: hint,
  prefixIcon: Icon(icon, size: 19, color: const Color(0xff748075)),
  filled: true,
  fillColor: Colors.white,
  contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(13),
    borderSide: const BorderSide(color: Color(0xffe2e4dc)),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(13),
    borderSide: const BorderSide(color: Color(0xffe2e4dc)),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(13),
    borderSide: const BorderSide(color: Color(0xff315c48), width: 1.5),
  ),
);

String _dateLabel(DateTime date) {
  const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${weekdays[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}';
}
