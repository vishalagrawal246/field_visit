import 'package:flutter/material.dart';

import '../models/visit.dart';
import '../repositories/visit_repository.dart';
import '../utils/visit_form_decoration.dart';
import '../widgets/field_label.dart';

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
              const FieldLabel('SHOP NAME'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _shopController,
                textCapitalization: TextCapitalization.words,
                decoration: visitFormDecoration(
                  'e.g. Greenleaf Grocers',
                  Icons.storefront_outlined,
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter the shop name'
                    : null,
              ),
              const SizedBox(height: 22),
              const FieldLabel('OUTCOME'),
              const SizedBox(height: 8),
              DropdownButtonFormField<VisitOutcome>(
                initialValue: _outcome,
                decoration: visitFormDecoration('', Icons.check_circle_outline),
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
              const FieldLabel('NOTE · OPTIONAL'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _noteController,
                minLines: 3,
                maxLines: 5,
                textCapitalization: TextCapitalization.sentences,
                decoration: visitFormDecoration(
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
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}
