import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/status_chip.dart';
import '../../models/prescription.dart';

class PatientPrescriptionDetailScreen extends ConsumerWidget {
  final String prescriptionId;
  const PatientPrescriptionDetailScreen({super.key, required this.prescriptionId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(mockStoreProvider);
    final matches = store.prescriptions.where((p) => p.id == prescriptionId).toList();
    final rx = matches.isEmpty ? null : matches.first;

    if (rx == null) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('Prescription not found.'),
        TextButton(onPressed: () => context.go('/patient/prescriptions'), child: const Text('Back')),
      ]));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            IconButton(onPressed: () => context.go('/patient/prescriptions'), icon: const Icon(Icons.arrow_back)),
            const SizedBox(width: 4),
            Expanded(child: Text('Prescription ${rx.id}', style: Theme.of(context).textTheme.headlineSmall)),
            StatusChip.prescription(rx.status),
          ]),
          const SizedBox(height: 16),
          LayoutBuilder(builder: (context, constraints) {
            final wide = constraints.maxWidth > 980;
            final left = Column(children: [
              _block(context, 'Prescription details', Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _kv('Patient', rx.patientName),
                _kv('Prescriber', rx.prescriberName),
                _kv('Pharmacy', rx.pharmacyName),
                _kv('Diagnosis', rx.diagnosis ?? '—'),
                _kv('Issued', DateFormat('MMM d, yyyy HH:mm').format(rx.issuedAt)),
                _kv('Expires', DateFormat('MMM d, yyyy HH:mm').format(rx.expiresAt)),
                _kv('Status', rx.status.label),
              ])),
              const SizedBox(height: 16),
              _block(context, 'Medications', Column(children: [
                for (final m in rx.medications)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: AppColors.surfaceAlt, borderRadius: BorderRadius.circular(10)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${m.name} ${m.strength}', style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.text)),
                      const SizedBox(height: 4),
                      Text('${m.dose} • ${m.frequency} • ${m.duration} • Qty: ${m.quantity}', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                      if (m.instructions.isNotEmpty) ...[const SizedBox(height: 4), Text(m.instructions, style: const TextStyle(fontSize: 12, color: AppColors.textMuted))],
                    ]),
                  ),
              ])),
            ]);
            final right = Column(children: [
              _block(context, 'Secure pickup token (demo)', Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Show this token/QR at the pharmacy for verification. In real integration this token is issued by the backend and is never generated on the client.', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                const SizedBox(height: 14),
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                    child: rx.secureToken == null
                        ? const SizedBox(width: 180, height: 180, child: Center(child: Text('No token available')))
                        : QrImageView(data: rx.secureToken!, size: 180, backgroundColor: Colors.white),
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(8)),
                  child: SelectableText(rx.secureToken ?? '—', style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primaryDark, letterSpacing: 0.5)),
                ),
                const SizedBox(height: 10),
                Row(children: [
                  OutlinedButton.icon(
                    onPressed: rx.secureToken == null ? null : () async {
                      await Clipboard.setData(ClipboardData(text: rx.secureToken!));
                      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Token copied (demo).')));
                    },
                    icon: const Icon(Icons.copy_outlined, size: 18),
                    label: const Text('Copy token'),
                  ),
                ]),
                const SizedBox(height: 10),
                _kv('Expires', DateFormat('MMM d, yyyy HH:mm').format(rx.expiresAt)),
                _kv('Verification status', rx.status == PrescriptionStatus.pending ? 'Ready for pharmacy verification' : rx.status.label),
              ])),
              const SizedBox(height: 16),
              _block(context, 'Pharmacy / fulfilment', Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _kv('Pharmacy', rx.pharmacyName),
                _kv('Fulfilment', rx.status == PrescriptionStatus.dispensed ? 'Dispensed' : rx.status == PrescriptionStatus.claimed ? 'Claimed' : 'Awaiting pharmacy action'),
                const SizedBox(height: 8),
                const Text('For delivery status, see the Deliveries tab.', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
              ])),
            ]);
            if (wide) return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: left), const SizedBox(width: 16), Expanded(child: right)]);
            return Column(children: [left, const SizedBox(height: 16), right]);
          }),
        ],
      ),
    );
  }

  Widget _block(BuildContext context, String title, Widget child) {
    return Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 12),
      child,
    ])));
  }

  Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 120, child: Text(k, style: const TextStyle(fontSize: 12, color: AppColors.textMuted))),
          Expanded(child: Text(v, style: const TextStyle(fontSize: 13, color: AppColors.text, fontWeight: FontWeight.w500))),
        ]),
      );
}
