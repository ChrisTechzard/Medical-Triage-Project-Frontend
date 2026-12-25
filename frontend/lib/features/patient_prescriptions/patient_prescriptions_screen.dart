import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/status_chip.dart';

class PatientPrescriptionsScreen extends ConsumerWidget {
  const PatientPrescriptionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(mockStoreProvider);
    final user = ref.watch(currentUserProvider);
    // Demo: show prescriptions for logged-in patient id; also show any with same name for realism.
    final items = store.prescriptions.where((p) => p.patientId == user?.id || p.patientName == user?.name).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('My prescriptions', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 4),
          const Text('View your prescriptions, secure token, and fulfilment status. (Demo data)', style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 16),
          if (items.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(children: const [
                  Icon(Icons.receipt_long_outlined, size: 40, color: AppColors.textMuted),
                  SizedBox(height: 8),
                  Text('No prescriptions yet.', style: TextStyle(color: AppColors.textSecondary)),
                ]),
              ),
            )
          else
            ...items.map((rx) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(AppSpacing.radius),
                      onTap: () => context.go('/patient/prescriptions/${rx.id}'),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              width: 44, height: 44,
                              decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(12)),
                              child: const Icon(Icons.medication_outlined, color: AppColors.primary),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text('${rx.id} • ${rx.diagnosis ?? 'Prescription'}', style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.text)),
                                const SizedBox(height: 4),
                                Text('${rx.medications.length} medication(s) • Prescribed by ${rx.prescriberName}', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                                const SizedBox(height: 2),
                                Text('Issued ${DateFormat('MMM d, yyyy').format(rx.issuedAt)} • Expires ${DateFormat('MMM d, yyyy').format(rx.expiresAt)}', style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                              ]),
                            ),
                            const SizedBox(width: 12),
                            StatusChip.prescription(rx.status),
                            const SizedBox(width: 8),
                            const Icon(Icons.chevron_right, color: AppColors.textMuted),
                          ],
                        ),
                      ),
                    ),
                  ),
                )),
        ],
      ),
    );
  }
}
