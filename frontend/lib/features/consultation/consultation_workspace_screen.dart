import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/status_chip.dart';
import '../../models/consultation.dart';
import '../../models/prescription.dart';

class ConsultationWorkspaceScreen extends ConsumerStatefulWidget {
  final String consultationId;
  const ConsultationWorkspaceScreen({super.key, required this.consultationId});

  @override
  ConsumerState<ConsultationWorkspaceScreen> createState() => _ConsultationWorkspaceScreenState();
}

class _ConsultationWorkspaceScreenState extends ConsumerState<ConsultationWorkspaceScreen> {
  final _notes = TextEditingController();
  final _diagnosis = TextEditingController();
  final _followUp = TextEditingController();
  bool _loaded = false;
  bool _dirty = false;
  bool _saving = false;

  // Prescription builder
  final List<_MedDraft> _meds = [];
  bool _submittingRx = false;

  @override
  void dispose() {
    _notes.dispose();
    _diagnosis.dispose();
    _followUp.dispose();
    for (final m in _meds) {
      m.dispose();
    }
    super.dispose();
  }

  void _loadFrom(Consultation c) {
    if (_loaded) return;
    _notes.text = c.notes ?? '';
    _diagnosis.text = c.diagnosis ?? '';
    _followUp.text = c.followUp ?? '';
    _loaded = true;
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Future<void> _save(Consultation c) async {
    setState(() => _saving = true);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    ref.read(mockStoreProvider).updateConsultation(
          c.id,
          notes: _notes.text.trim(),
          diagnosis: _diagnosis.text.trim(),
          followUp: _followUp.text.trim(),
        );
    if (!mounted) return;
    setState(() {
      _saving = false;
      _dirty = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Consultation notes saved (demo).')));
  }

  Future<void> _complete(Consultation c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Complete consultation?'),
        content: const Text('Mark this consultation as completed. Make sure notes and diagnosis are saved.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Complete')),
        ],
      ),
    );
    if (ok != true) return;
    ref.read(mockStoreProvider).updateConsultation(
          c.id,
          notes: _notes.text.trim(),
          diagnosis: _diagnosis.text.trim(),
          followUp: _followUp.text.trim(),
          status: ConsultationStatus.completed,
        );
    setState(() => _dirty = false);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Consultation marked as completed (demo).')));
  }

  Future<void> _escalate(Consultation c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Escalate case?'),
        content: const Text('This will mark the case as escalated. In real integration this should trigger the backend escalation workflow.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger), onPressed: () => Navigator.pop(context, true), child: const Text('Escalate')),
        ],
      ),
    );
    if (ok != true) return;
    ref.read(mockStoreProvider).escalateConsultation(c.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Case escalated (demo).')));
  }

  void _addMedication() {
    setState(() => _meds.add(_MedDraft()));
    _markDirty();
  }

  void _removeMedication(int i) {
    setState(() {
      _meds[i].dispose();
      _meds.removeAt(i);
    });
    _markDirty();
  }

  Future<void> _submitPrescription(Consultation c) async {
    if (_meds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add at least one medication.')));
      return;
    }
    for (var i = 0; i < _meds.length; i++) {
      if (!_meds[i].isValid) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Medication ${i + 1} is missing required fields.')));
        return;
      }
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm prescription'),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Patient: ${c.patientName}', style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              const Text('Medications:'),
              const SizedBox(height: 6),
              for (final m in _meds)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text('• ${m.name.text} ${m.strength.text} — ${m.frequency.text} for ${m.duration.text}', style: const TextStyle(fontSize: 13)),
                ),
              const SizedBox(height: 12),
              const Text('This will create a prescription (demo). In real integration this calls the backend and uses the server-issued token/ID.', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Confirm & issue')),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _submittingRx = true);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final rx = ref.read(mockStoreProvider).createPrescription(
          consultationId: c.id,
          patientId: c.patientId,
          patientName: c.patientName,
          diagnosis: _diagnosis.text.trim(),
          notes: _notes.text.trim(),
          medications: _meds.map((m) => m.toMedication()).toList(),
        );
    if (!mounted) return;
    setState(() => _submittingRx = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Prescription ${rx.id} created (demo). Token: ${rx.secureToken}')));
  }

  @override
  Widget build(BuildContext context) {
    final store = ref.watch(mockStoreProvider);
    Consultation? found;
    for (final item in store.consultations) {
      if (item.id == widget.consultationId) {
        found = item;
        break;
      }
    }

    if (found == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search_off, size: 40, color: AppColors.textMuted),
            const SizedBox(height: 8),
            const Text('Consultation not found.'),
            const SizedBox(height: 8),
            TextButton(onPressed: () => context.go('/gp/queue'), child: const Text('Back to queue')),
          ],
        ),
      );
    }
    final c = found;
    _loadFrom(c);

    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(onPressed: () => context.go('/gp/queue'), icon: const Icon(Icons.arrow_back)),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Consultation workspace', style: Theme.of(context).textTheme.headlineSmall),
                          Text('${c.patientName} • ${c.id} • ${DateFormat('MMM d, yyyy HH:mm').format(c.scheduledAt)}', style: const TextStyle(color: AppColors.textSecondary)),
                        ],
                      ),
                    ),
                    StatusChip.triage(c.priority),
                    const SizedBox(width: 8),
                    StatusChip.consultation(c.status),
                    const SizedBox(width: 12),
                    if (_dirty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(color: AppColors.warningBg, borderRadius: BorderRadius.circular(20)),
                        child: const Text('Unsaved changes', style: TextStyle(fontSize: 12, color: AppColors.warning, fontWeight: FontWeight.w600)),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(onPressed: _saving ? null : () => _save(c), icon: const Icon(Icons.save_outlined, size: 18), label: Text(_saving ? 'Saving...' : 'Save notes')),
                    OutlinedButton.icon(onPressed: () => _escalate(c), icon: const Icon(Icons.warning_amber_rounded, size: 18), label: const Text('Escalate')),
                    ElevatedButton.icon(onPressed: c.status == ConsultationStatus.completed ? null : () => _complete(c), icon: const Icon(Icons.check_circle_outline, size: 18), label: const Text('Mark completed')),
                  ],
                ),
                const SizedBox(height: 12),
                const TabBar(
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  tabs: [
                    Tab(text: 'Overview & Notes'),
                    Tab(text: 'Prescription builder'),
                    Tab(text: 'Video / Chat'),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: TabBarView(
              children: [
                _OverviewTab(
                  consultation: c,
                  notes: _notes,
                  diagnosis: _diagnosis,
                  followUp: _followUp,
                  onChanged: _markDirty,
                ),
                _PrescriptionTab(
                  consultation: c,
                  meds: _meds,
                  submitting: _submittingRx,
                  onAdd: _addMedication,
                  onRemove: _removeMedication,
                  onChanged: _markDirty,
                  onSubmit: () => _submitPrescription(c),
                  existingPrescriptions: store.prescriptions.where((p) => p.consultationId == c.id).toList(),
                ),
                const _UnavailableCommsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  final Consultation consultation;
  final TextEditingController notes;
  final TextEditingController diagnosis;
  final TextEditingController followUp;
  final VoidCallback onChanged;
  const _OverviewTab({required this.consultation, required this.notes, required this.diagnosis, required this.followUp, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final c = consultation;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: LayoutBuilder(builder: (context, constraints) {
        final wide = constraints.maxWidth > 1000;
        final left = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CardBlock(
              title: 'Patient context',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _kv('Name', c.patientName),
                  _kv('Age / Sex', '${c.patientAge} years • ${c.patientSex}'),
                  _kv('Patient ID', c.patientId),
                  _kv('Assigned GP', c.gpName ?? '—'),
                  const SizedBox(height: 10),
                  const Text('Allergies', style: TextStyle(fontSize: 12, color: AppColors.textMuted, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  Wrap(spacing: 6, runSpacing: 6, children: c.allergies.isEmpty ? [const Text('None reported', style: TextStyle(fontSize: 13))] : c.allergies.map((a) => Chip(label: Text(a), backgroundColor: AppColors.dangerBg, side: const BorderSide(color: Color(0xFFF4CACA)))).toList()),
                  const SizedBox(height: 10),
                  const Text('Current medications', style: TextStyle(fontSize: 12, color: AppColors.textMuted, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  if (c.currentMedications.isEmpty) const Text('None reported', style: TextStyle(fontSize: 13))
                  else ...c.currentMedications.map((m) => Padding(padding: const EdgeInsets.only(bottom: 4), child: Text('• $m', style: const TextStyle(fontSize: 13)))),
                  const SizedBox(height: 10),
                  const Text('History', style: TextStyle(fontSize: 12, color: AppColors.textMuted, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  ...c.history.map((h) => Padding(padding: const EdgeInsets.only(bottom: 4), child: Text('• $h', style: const TextStyle(fontSize: 13)))),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _CardBlock(
              title: 'Triage & intake',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [const Text('Priority: ', style: TextStyle(color: AppColors.textSecondary)), StatusChip.triage(c.priority)]),
                  const SizedBox(height: 10),
                  _kv('Complaint', c.complaint),
                  _kv('Symptoms', c.symptoms),
                  const SizedBox(height: 8),
                  const Text('Triage summary', style: TextStyle(fontSize: 12, color: AppColors.textMuted, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: AppColors.surfaceAlt, borderRadius: BorderRadius.circular(8)),
                    child: Text(c.triageSummary ?? 'No triage summary available.', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                  ),
                ],
              ),
            ),
          ],
        );

        final right = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CardBlock(
              title: 'Clinical notes',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Record consultation notes. Save explicitly before leaving.', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: notes,
                    maxLines: 6,
                    onChanged: (_) => onChanged(),
                    decoration: const InputDecoration(hintText: 'Enter clinical notes...'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _CardBlock(
              title: 'Diagnosis / outcome',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: diagnosis,
                    maxLines: 2,
                    onChanged: (_) => onChanged(),
                    decoration: const InputDecoration(labelText: 'Diagnosis / outcome', hintText: 'e.g. Acute upper respiratory infection'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: followUp,
                    maxLines: 3,
                    onChanged: (_) => onChanged(),
                    decoration: const InputDecoration(labelText: 'Follow-up instructions', hintText: 'Advice, return precautions, follow-up timeframe...'),
                  ),
                ],
              ),
            ),
          ],
        );

        if (wide) {
          return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: left), const SizedBox(width: 16), Expanded(child: right)]);
        }
        return Column(children: [left, const SizedBox(height: 16), right]);
      }),
    );
  }

  Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 110, child: Text(k, style: const TextStyle(fontSize: 12, color: AppColors.textMuted))),
          Expanded(child: Text(v, style: const TextStyle(fontSize: 13, color: AppColors.text, fontWeight: FontWeight.w500))),
        ]),
      );
}

class _PrescriptionTab extends StatelessWidget {
  final Consultation consultation;
  final List<_MedDraft> meds;
  final bool submitting;
  final VoidCallback onAdd;
  final void Function(int) onRemove;
  final VoidCallback onChanged;
  final VoidCallback onSubmit;
  final List<Prescription> existingPrescriptions;
  const _PrescriptionTab({required this.consultation, required this.meds, required this.submitting, required this.onAdd, required this.onRemove, required this.onChanged, required this.onSubmit, required this.existingPrescriptions});

  @override
  Widget build(BuildContext context) {
    final c = consultation;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (c.allergies.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(color: AppColors.warningBg, borderRadius: BorderRadius.circular(8), border: Border.all(color: const Color(0xFFF3DDAA))),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.warning_amber_rounded, color: AppColors.warning, size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text('Allergy check: ${c.allergies.join(', ')}. Review before prescribing.', style: const TextStyle(fontSize: 13, color: Color(0xFF8A5A00)))),
                ],
              ),
            ),
          Row(
            children: [
              Expanded(child: Text('Prescription builder', style: Theme.of(context).textTheme.titleLarge)),
              OutlinedButton.icon(onPressed: onAdd, icon: const Icon(Icons.add), label: const Text('Add medication')),
              const SizedBox(width: 8),
              ElevatedButton.icon(onPressed: submitting ? null : onSubmit, icon: submitting ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.send_outlined, size: 18), label: Text(submitting ? 'Issuing...' : 'Review & issue')),
            ],
          ),
          const SizedBox(height: 6),
          const Text('Demo builder. In real integration, submission calls the backend and the prescription/token/status come from the server.', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
          const SizedBox(height: 16),
          if (meds.isEmpty)
            _CardBlock(title: 'Medications', child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Center(child: Column(children: [
                const Icon(Icons.medication_outlined, size: 36, color: AppColors.textMuted),
                const SizedBox(height: 8),
                const Text('No medications added yet.'),
                const SizedBox(height: 8),
                TextButton.icon(onPressed: onAdd, icon: const Icon(Icons.add), label: const Text('Add medication')),
              ])),
            ))
          else
            for (var i = 0; i < meds.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _MedicationCard(index: i, draft: meds[i], onRemove: () => onRemove(i), onChanged: onChanged),
              ),
          const SizedBox(height: 16),
          _CardBlock(
            title: 'Prescriptions issued for this consultation',
            child: existingPrescriptions.isEmpty
                ? const Text('No prescriptions issued yet for this consultation.', style: TextStyle(color: AppColors.textSecondary))
                : Column(
                    children: [
                      for (final rx in existingPrescriptions)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.receipt_long_outlined, color: AppColors.primary),
                          title: Text('${rx.id} — ${rx.medications.length} medication(s)', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                          subtitle: Text('Issued ${DateFormat('MMM d, HH:mm').format(rx.issuedAt)} • Token: ${rx.secureToken ?? '—'}'),
                          trailing: StatusChip.prescription(rx.status),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _MedicationCard extends StatelessWidget {
  final int index;
  final _MedDraft draft;
  final VoidCallback onRemove;
  final VoidCallback onChanged;
  const _MedicationCard({required this.index, required this.draft, required this.onRemove, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    InputDecoration dec(String label, {String? hint}) => InputDecoration(labelText: label, hintText: hint, isDense: true);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Medication ${index + 1}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                const Spacer(),
                IconButton(onPressed: onRemove, icon: const Icon(Icons.delete_outline, color: AppColors.danger), tooltip: 'Remove'),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SizedBox(width: 260, child: TextField(controller: draft.name, onChanged: (_) => onChanged(), decoration: dec('Medicine name *', hint: 'e.g. Amoxicillin'))),
                SizedBox(width: 140, child: TextField(controller: draft.strength, onChanged: (_) => onChanged(), decoration: dec('Strength *', hint: '500mg'))),
                SizedBox(width: 140, child: TextField(controller: draft.dose, onChanged: (_) => onChanged(), decoration: dec('Dose *', hint: '1 tablet'))),
                SizedBox(width: 200, child: TextField(controller: draft.frequency, onChanged: (_) => onChanged(), decoration: dec('Frequency *', hint: 'Every 8 hours'))),
                SizedBox(width: 140, child: TextField(controller: draft.duration, onChanged: (_) => onChanged(), decoration: dec('Duration *', hint: '7 days'))),
                SizedBox(width: 140, child: TextField(controller: draft.quantity, onChanged: (_) => onChanged(), decoration: dec('Quantity *', hint: '21 tablets'))),
                SizedBox(width: 420, child: TextField(controller: draft.instructions, onChanged: (_) => onChanged(), decoration: dec('Instructions', hint: 'Take after food...'))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _UnavailableCommsTab extends StatelessWidget {
  const _UnavailableCommsTab();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56, height: 56,
                  decoration: BoxDecoration(color: AppColors.infoBg, borderRadius: BorderRadius.circular(16)),
                  child: const Icon(Icons.videocam_off_outlined, color: AppColors.info, size: 28),
                ),
                const SizedBox(height: 14),
                Text('Video/chat not connected', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                const Text(
                  'This workspace includes a placeholder for video/chat. No real video or messaging service is configured in the repository, '
                  'so this build does not simulate calls or messages. Connect a real provider/backend contract to enable it.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CardBlock extends StatelessWidget {
  final String title;
  final Widget child;
  const _CardBlock({required this.title, required this.child});
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          child,
        ]),
      ),
    );
  }
}

class _MedDraft {
  final name = TextEditingController();
  final strength = TextEditingController();
  final dose = TextEditingController();
  final frequency = TextEditingController();
  final duration = TextEditingController();
  final quantity = TextEditingController();
  final instructions = TextEditingController();

  bool get isValid =>
      name.text.trim().isNotEmpty &&
      strength.text.trim().isNotEmpty &&
      dose.text.trim().isNotEmpty &&
      frequency.text.trim().isNotEmpty &&
      duration.text.trim().isNotEmpty &&
      quantity.text.trim().isNotEmpty;

  MedicationItem toMedication() => MedicationItem(
        name: name.text.trim(),
        strength: strength.text.trim(),
        dose: dose.text.trim(),
        frequency: frequency.text.trim(),
        duration: duration.text.trim(),
        quantity: quantity.text.trim(),
        instructions: instructions.text.trim(),
      );

  void dispose() {
    name.dispose();
    strength.dispose();
    dose.dispose();
    frequency.dispose();
    duration.dispose();
    quantity.dispose();
    instructions.dispose();
  }
}
