import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/status_chip.dart';
import '../../models/delivery.dart';

class PharmacyDeliveriesScreen extends ConsumerWidget {
  const PharmacyDeliveriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(mockStoreProvider);
    final items = store.deliveries;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Delivery orders', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 4),
          const Text('Manage preparation and dispatch status. (Demo state updates; no real courier integration.)', style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 16),
          for (final d in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text('Delivery ${d.id} • ${d.prescriptionId}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15))),
                      StatusChip.delivery(d.status),
                    ]),
                    const SizedBox(height: 8),
                    Text('Patient: ${d.patientName} • ${d.address}', style: const TextStyle(color: AppColors.textSecondary)),
                    const SizedBox(height: 4),
                    Text('ETA: ${d.eta == null ? '—' : DateFormat('MMM d, HH:mm').format(d.eta!)}   |   Rider: ${d.riderName ?? 'Not assigned'}', style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                    if (d.note != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text('Note: ${d.note}', style: const TextStyle(fontSize: 12, color: AppColors.textMuted))),
                    const SizedBox(height: 12),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      ElevatedButton.icon(
                        onPressed: (d.status == DeliveryStatus.delivered || d.status == DeliveryStatus.failed || d.status == DeliveryStatus.cancelled)
                            ? null
                            : () => ref.read(mockStoreProvider).advanceDelivery(d.id),
                        icon: const Icon(Icons.arrow_forward, size: 18),
                        label: const Text('Advance status'),
                      ),
                      OutlinedButton.icon(
                        onPressed: (d.status == DeliveryStatus.delivered || d.status == DeliveryStatus.failed || d.status == DeliveryStatus.cancelled)
                            ? null
                            : () => ref.read(mockStoreProvider).markDeliveryFailed(d.id),
                        icon: const Icon(Icons.error_outline, size: 18),
                        label: const Text('Mark failed'),
                      ),
                    ]),
                  ]),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
