import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/status_chip.dart';
import '../../models/prescription.dart';

class PharmacyDashboardScreen extends ConsumerWidget {
  const PharmacyDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(mockStoreProvider);
    final all = store.prescriptions;
    final pending = all.where((p) => p.status == PrescriptionStatus.pending).toList();
    final dispensed = all.where((p) => p.status == PrescriptionStatus.dispensed || p.status == PrescriptionStatus.claimed).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Pharmacy dashboard', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 4),
          const Text('Manage incoming prescriptions and dispensing actions. (Demo data)', style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 16),
          Wrap(spacing: 16, runSpacing: 16, children: [
            _stat(context, 'Pending', '${pending.length}', Icons.pending_actions_outlined, AppColors.warning),
            _stat(context, 'Dispensed/Claimed', '${dispensed.length}', Icons.check_circle_outline, AppColors.success),
            _stat(context, 'All prescriptions', '${all.length}', Icons.receipt_long_outlined, AppColors.primary),
          ]),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(child: Text('Incoming / pending prescriptions', style: Theme.of(context).textTheme.titleLarge)),
            ElevatedButton.icon(onPressed: () => context.go('/pharmacy/verify'), icon: const Icon(Icons.verified_outlined, size: 18), label: const Text('Verify token')),
          ]),
          const SizedBox(height: 12),
          if (pending.isEmpty)
            const Card(child: Padding(padding: EdgeInsets.all(24), child: Text('No pending prescriptions.')))
          else
            Card(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('Prescription')),
                    DataColumn(label: Text('Patient')),
                    DataColumn(label: Text('Prescriber')),
                    DataColumn(label: Text('Issued')),
                    DataColumn(label: Text('Status')),
                    DataColumn(label: Text('Action')),
                  ],
                  rows: [
                    for (final rx in pending)
                      DataRow(cells: [
                        DataCell(Text(rx.id, style: const TextStyle(fontWeight: FontWeight.w600))),
                        DataCell(Text(rx.patientName)),
                        DataCell(Text(rx.prescriberName)),
                        DataCell(Text(DateFormat('MMM d, HH:mm').format(rx.issuedAt))),
                        DataCell(StatusChip.prescription(rx.status)),
                        DataCell(TextButton(onPressed: () => context.go('/pharmacy/verify'), child: const Text('Verify / dispense'))),
                      ]),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 20),
          Text('Recently dispensed', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: dispensed.isEmpty
                  ? const Padding(padding: EdgeInsets.all(16), child: Text('No dispensed prescriptions yet.'))
                  : Column(
                      children: [
                        for (final rx in dispensed.take(5))
                          ListTile(
                            leading: const Icon(Icons.medication_outlined, color: AppColors.primary),
                            title: Text('${rx.id} — ${rx.patientName}'),
                            subtitle: Text('${rx.medications.length} medication(s) • ${rx.pharmacyName}'),
                            trailing: StatusChip.prescription(rx.status),
                          ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stat(BuildContext context, String title, String value, IconData icon, Color color) {
    return SizedBox(
      width: 220,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Container(width: 42, height: 42, decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: color)),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              Text(value, style: Theme.of(context).textTheme.headlineSmall),
            ]),
          ]),
        ),
      ),
    );
  }
}
