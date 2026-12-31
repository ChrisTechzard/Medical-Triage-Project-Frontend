import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/status_chip.dart';
import '../../models/consultation.dart';

class GpDashboardScreen extends ConsumerWidget {
  const GpDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(mockStoreProvider);
    final user = ref.watch(currentUserProvider);
    final doctorName = (user?.name ?? '').trim().isNotEmpty ? user!.name.trim() : 'Doctor';
    final greeting = doctorName.startsWith('Dr.') ? doctorName : 'Dr. $doctorName';
    final all = store.consultations;
    final queued = all.where((c) => c.status == ConsultationStatus.queued).toList()
      ..sort((a, b) => a.priority.rank.compareTo(b.priority.rank));
    final active = all.where((c) => c.status == ConsultationStatus.active).toList();
    final completed = all.where((c) => c.status == ConsultationStatus.completed).toList();
    final escalated = all.where((c) => c.status == ConsultationStatus.escalated).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Welcome back, $greeting', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 6),
          Text('Here is your consultation overview for today.', style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 24),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              _StatCard(title: 'Queued', value: '${queued.length}', icon: Icons.list_alt_outlined, color: AppColors.warning, subtitle: 'Awaiting consultation'),
              _StatCard(title: 'Active', value: '${active.length}', icon: Icons.medical_services_outlined, color: AppColors.info, subtitle: 'In progress now'),
              _StatCard(title: 'Completed', value: '${completed.length}', icon: Icons.check_circle_outline, color: AppColors.success, subtitle: 'Finished consultations'),
              _StatCard(title: 'Escalated', value: '${escalated.length}', icon: Icons.warning_amber_rounded, color: AppColors.danger, subtitle: 'Needs urgent attention'),
            ],
          ),
          const SizedBox(height: 24),
          LayoutBuilder(builder: (context, constraints) {
            final wide = constraints.maxWidth > 980;
            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: _QueuePreview(items: queued.take(5).toList())),
                  const SizedBox(width: 16),
                  Expanded(flex: 2, child: _PriorityBreakdown(all: all)),
                ],
              );
            }
            return Column(
              children: [
                _QueuePreview(items: queued.take(5).toList()),
                const SizedBox(height: 16),
                _PriorityBreakdown(all: all),
              ],
            );
          }),
          const SizedBox(height: 16),
          LayoutBuilder(builder: (context, constraints) {
            final wide = constraints.maxWidth > 980;
            final left = _ConsultationListCard(
              title: 'Active consultations',
              empty: 'No active consultations.',
              items: active,
              onOpen: (id) => context.go('/gp/consultation/$id'),
            );
            final right = _ConsultationListCard(
              title: 'Recently completed',
              empty: 'No completed consultations yet.',
              items: completed.take(4).toList(),
              onOpen: (id) => context.go('/gp/consultation/$id'),
            );
            if (wide) {
              return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: left), const SizedBox(width: 16), Expanded(child: right)]);
            }
            return Column(children: [left, const SizedBox(height: 16), right]);
          }),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;
  const _StatCard({required this.title, required this.value, required this.subtitle, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 2),
                    Text(value, style: Theme.of(context).textTheme.headlineSmall),
                    Text(subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QueuePreview extends StatelessWidget {
  final List<Consultation> items;
  const _QueuePreview({required this.items});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text('Triage queue (priority)', style: Theme.of(context).textTheme.titleLarge)),
                TextButton(onPressed: () => context.go('/gp/queue'), child: const Text('View all')),
              ],
            ),
            const SizedBox(height: 8),
            if (items.isEmpty)
              const _EmptyState(message: 'No patients in queue. New triaged cases will appear here.')
            else
              ...items.map((c) => _QueueRow(consultation: c)),
          ],
        ),
      ),
    );
  }
}

class _QueueRow extends StatelessWidget {
  final Consultation consultation;
  const _QueueRow({required this.consultation});

  @override
  Widget build(BuildContext context) {
    final c = consultation;
    final time = DateFormat('HH:mm').format(c.scheduledAt);
    return InkWell(
      onTap: () => context.go('/gp/consultation/${c.id}'),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.borderLight))),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.primaryLight,
              child: Text(c.patientName.split(' ').map((e) => e[0]).take(2).join(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c.patientName, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.text)),
                  const SizedBox(height: 2),
                  Text(c.complaint, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                StatusChip.triage(c.priority),
                const SizedBox(height: 4),
                Text(time, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
              ],
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}

class _PriorityBreakdown extends StatelessWidget {
  final List<Consultation> all;
  const _PriorityBreakdown({required this.all});

  @override
  Widget build(BuildContext context) {
    int count(TriagePriority p) => all.where((c) => c.priority == p && c.status != ConsultationStatus.completed).length;
    final max = [count(TriagePriority.emergency), count(TriagePriority.urgent), count(TriagePriority.routine), count(TriagePriority.selfCare)].fold<int>(1, (a, b) => a > b ? a : b);

    Widget bar(String label, int value, Color color) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary))),
                Text('$value', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.text)),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: value / max,
                minHeight: 8,
                backgroundColor: AppColors.borderLight,
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
          ],
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Triage priority breakdown', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            const Text('Open cases by urgency level (demo data).', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
            const SizedBox(height: 12),
            bar('Emergency', count(TriagePriority.emergency), AppColors.triageEmergency),
            bar('Urgent', count(TriagePriority.urgent), AppColors.triageUrgent),
            bar('Routine', count(TriagePriority.routine), AppColors.triageRoutine),
            bar('Self-care', count(TriagePriority.selfCare), AppColors.triageSelfCare),
          ],
        ),
      ),
    );
  }
}

class _ConsultationListCard extends StatelessWidget {
  final String title;
  final String empty;
  final List<Consultation> items;
  final void Function(String id) onOpen;
  const _ConsultationListCard({required this.title, required this.empty, required this.items, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            if (items.isEmpty)
              _EmptyState(message: empty)
            else
              for (final c in items)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  onTap: () => onOpen(c.id),
                  leading: CircleAvatar(
                    backgroundColor: AppColors.surfaceAlt,
                    child: Text(c.patientName.split(' ').map((e) => e[0]).take(2).join(), style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w700)),
                  ),
                  title: Text(c.patientName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  subtitle: Text(c.complaint, maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: StatusChip.consultation(c.status),
                ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String message;
  const _EmptyState({required this.message});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppColors.surfaceAlt, borderRadius: BorderRadius.circular(10)),
      child: Text(message, style: const TextStyle(color: AppColors.textSecondary)),
    );
  }
}
