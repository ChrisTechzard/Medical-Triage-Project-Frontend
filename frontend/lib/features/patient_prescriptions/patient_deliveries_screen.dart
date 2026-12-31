import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/status_chip.dart';
import '../../models/delivery.dart';

class PatientDeliveriesScreen extends ConsumerWidget {
  const PatientDeliveriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(mockStoreProvider);
    final user = ref.watch(currentUserProvider);
    final items = store.deliveries.where((d) => d.patientName == user?.name || user?.id == 'patient-1').toList();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Delivery tracking', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 4),
          const Text('Track prescription delivery status and rider details (demo).', style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 16),
          if (items.isEmpty)
            const Card(child: Padding(padding: EdgeInsets.all(24), child: Text('No delivery orders yet.')))
          else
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
                      const SizedBox(height: 10),
                      _row('Pharmacy', d.pharmacyName),
                      _row('Address', d.address),
                      _row('Created', DateFormat('MMM d, yyyy HH:mm').format(d.createdAt)),
                      _row('ETA', d.eta == null ? '—' : DateFormat('MMM d, yyyy HH:mm').format(d.eta!)),
                      _row('Rider', d.riderName == null ? 'Not assigned' : '${d.riderName} (${d.riderPhone ?? 'no phone'})'),
                      if (d.note != null) _row('Note', d.note!),
                      const SizedBox(height: 10),
                      _DeliveryTimeline(status: d.status),
                    ]),
                  ),
                ),
              ),
        ],
      ),
    );
  }

  Widget _row(String k, String v) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 90, child: Text(k, style: const TextStyle(fontSize: 12, color: AppColors.textMuted))),
          Expanded(child: Text(v, style: const TextStyle(fontSize: 13, color: AppColors.text))),
        ]),
      );
}

class _DeliveryTimeline extends StatelessWidget {
  final DeliveryStatus status;
  const _DeliveryTimeline({required this.status});

  @override
  Widget build(BuildContext context) {
    const steps = [
      DeliveryStatus.requested,
      DeliveryStatus.preparing,
      DeliveryStatus.readyForPickup,
      DeliveryStatus.dispatched,
      DeliveryStatus.inTransit,
      DeliveryStatus.delivered,
    ];
    final currentIndex = steps.indexOf(status);
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (var i = 0; i < steps.length; i++)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: i <= currentIndex ? AppColors.primaryLight : AppColors.surfaceAlt,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: i <= currentIndex ? AppColors.primaryMid : AppColors.borderLight),
            ),
            child: Text(
              steps[i].label,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: i <= currentIndex ? AppColors.primaryDark : AppColors.textMuted),
            ),
          ),
        if (status == DeliveryStatus.failed)
          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: AppColors.dangerBg, borderRadius: BorderRadius.circular(20)), child: const Text('Failed', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.danger))),
        if (status == DeliveryStatus.cancelled)
          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: const Color(0xFFF1F5F5), borderRadius: BorderRadius.circular(20)), child: const Text('Cancelled', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textMuted))),
      ],
    );
  }
}
