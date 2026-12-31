import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/status_chip.dart';
import '../../models/consultation.dart';

class GpQueueScreen extends ConsumerStatefulWidget {
  const GpQueueScreen({super.key});

  @override
  ConsumerState<GpQueueScreen> createState() => _GpQueueScreenState();
}

class _GpQueueScreenState extends ConsumerState<GpQueueScreen> {
  String _query = '';
  String _status = 'all';
  String _priority = 'all';

  @override
  Widget build(BuildContext context) {
    final store = ref.watch(mockStoreProvider);
    var items = store.consultations.toList();

    if (_query.trim().isNotEmpty) {
      final q = _query.toLowerCase();
      items = items.where((c) =>
          c.patientName.toLowerCase().contains(q) ||
          c.complaint.toLowerCase().contains(q) ||
          c.id.toLowerCase().contains(q)).toList();
    }
    if (_status != 'all') {
      items = items.where((c) => c.status.name == _status).toList();
    }
    if (_priority != 'all') {
      items = items.where((c) => c.priority.name == _priority).toList();
    }
    items.sort((a, b) {
      final byPriority = a.priority.rank.compareTo(b.priority.rank);
      if (byPriority != 0) return byPriority;
      return b.scheduledAt.compareTo(a.scheduledAt);
    });

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Consultation queue', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 4),
          const Text('Review assigned cases by triage priority and status. (Mock data)', style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: LayoutBuilder(builder: (context, constraints) {
                final wide = constraints.maxWidth >= 760;
                final search = TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search patient, complaint, or ID...',
                    prefixIcon: Icon(Icons.search),
                    isDense: true,
                  ),
                  onChanged: (v) => setState(() => _query = v),
                );
                final status = DropdownButtonFormField<String>(
                  initialValue: _status,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Status', isDense: true),
                  items: const [
                    DropdownMenuItem(value: 'all', child: Text('All statuses')),
                    DropdownMenuItem(value: 'queued', child: Text('Queued')),
                    DropdownMenuItem(value: 'active', child: Text('Active')),
                    DropdownMenuItem(value: 'completed', child: Text('Completed')),
                    DropdownMenuItem(value: 'escalated', child: Text('Escalated')),
                  ],
                  onChanged: (v) => setState(() => _status = v ?? 'all'),
                );
                final priority = DropdownButtonFormField<String>(
                  initialValue: _priority,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Triage priority', isDense: true),
                  items: const [
                    DropdownMenuItem(value: 'all', child: Text('All priorities')),
                    DropdownMenuItem(value: 'emergency', child: Text('Emergency')),
                    DropdownMenuItem(value: 'urgent', child: Text('Urgent')),
                    DropdownMenuItem(value: 'routine', child: Text('Routine')),
                    DropdownMenuItem(value: 'selfCare', child: Text('Self-care')),
                  ],
                  onChanged: (v) => setState(() => _priority = v ?? 'all'),
                );
                final count = Text('${items.length} case(s)', style: const TextStyle(color: AppColors.textMuted, fontSize: 13));

                if (wide) {
                  return Row(
                    children: [
                      Expanded(flex: 2, child: search),
                      const SizedBox(width: 12),
                      Expanded(child: status),
                      const SizedBox(width: 12),
                      Expanded(child: priority),
                      const SizedBox(width: 12),
                      count,
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    search,
                    const SizedBox(height: 12),
                    status,
                    const SizedBox(height: 12),
                    priority,
                    const SizedBox(height: 12),
                    count,
                  ],
                );
              }),
            ),
          ),
          const SizedBox(height: 16),
          if (items.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Center(
                  child: Column(
                    children: [
                      const Icon(Icons.inbox_outlined, size: 40, color: AppColors.textMuted),
                      const SizedBox(height: 8),
                      const Text('No consultations match your filters.', style: TextStyle(color: AppColors.textSecondary)),
                      const SizedBox(height: 8),
                      TextButton(onPressed: () => setState(() { _query = ''; _status = 'all'; _priority = 'all'; }), child: const Text('Clear filters')),
                    ],
                  ),
                ),
              ),
            )
          else
            Card(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  showCheckboxColumn: false,
                  columns: const [
                    DataColumn(label: Text('Patient')),
                    DataColumn(label: Text('Complaint')),
                    DataColumn(label: Text('Priority')),
                    DataColumn(label: Text('Status')),
                    DataColumn(label: Text('Scheduled')),
                    DataColumn(label: Text('Action')),
                  ],
                  rows: [
                    for (final c in items)
                      DataRow(
                        onSelectChanged: (_) => context.go('/gp/consultation/${c.id}'),
                        cells: [
                          DataCell(Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(c.patientName, style: const TextStyle(fontWeight: FontWeight.w600)),
                              Text('${c.patientAge} yrs • ${c.patientSex}', style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                            ],
                          )),
                          DataCell(SizedBox(width: 260, child: Text(c.complaint, maxLines: 2, overflow: TextOverflow.ellipsis))),
                          DataCell(StatusChip.triage(c.priority)),
                          DataCell(StatusChip.consultation(c.status)),
                          DataCell(Text(DateFormat('MMM d, HH:mm').format(c.scheduledAt))),
                          DataCell(TextButton(onPressed: () => context.go('/gp/consultation/${c.id}'), child: const Text('Open'))),
                        ],
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
