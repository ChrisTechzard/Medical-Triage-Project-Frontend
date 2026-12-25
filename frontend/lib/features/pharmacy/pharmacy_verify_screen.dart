import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/status_chip.dart';
import '../../models/prescription.dart';

class PharmacyVerifyScreen extends ConsumerStatefulWidget {
  const PharmacyVerifyScreen({super.key});
  @override
  ConsumerState<PharmacyVerifyScreen> createState() => _PharmacyVerifyScreenState();
}

class _PharmacyVerifyScreenState extends ConsumerState<PharmacyVerifyScreen> {
  final _tokenCtrl = TextEditingController();
  String? _result; // valid/invalid/expired/redeemed
  Prescription? _rx;
  bool _loading = false;
  String? _message;

  @override
  void dispose() {
    _tokenCtrl.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    final token = _tokenCtrl.text.trim();
    setState(() { _loading = true; _message = null; _result = null; _rx = null; });
    await Future<void>.delayed(const Duration(milliseconds: 350));
    final store = ref.read(mockStoreProvider);
    final result = store.verifyToken(token);
    final rx = store.prescriptionByToken(token);
    setState(() {
      _loading = false;
      _result = result;
      _rx = rx;
      _message = switch (result) {
        'valid' => 'Token is valid. Prescription details are shown below.',
        'expired' => 'This token/prescription has expired and cannot be dispensed.',
        'redeemed' => 'This token has already been redeemed/dispensed.',
        _ => 'Invalid token. No matching prescription was found.',
      };
    });
  }

  Future<void> _dispense() async {
    if (_rx == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm dispensing'),
        content: Text('Dispense prescription ${_rx!.id} for ${_rx!.patientName}? This action is recorded (demo).'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Confirm dispense')),
        ],
      ),
    );
    if (ok != true) return;
    ref.read(mockStoreProvider).dispensePrescription(_rx!.id);
    await _verify(); // refresh
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Prescription marked as dispensed (demo).')));
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Verify prescription token', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 4),
          const Text('Enter the patient token to verify and dispense. (Demo verification uses mock store; real integration must call backend.)', style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Token / QR payload', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Row(children: [
                  Expanded(
                    child: TextField(
                      controller: _tokenCtrl,
                      decoration: const InputDecoration(hintText: 'e.g. MYOD-RX-2001-7K4M-9Q2P', prefixIcon: Icon(Icons.qr_code_2_outlined)),
                      onSubmitted: (_) => _verify(),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: _loading ? null : _verify,
                      icon: _loading ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.verified_outlined),
                      label: const Text('Verify'),
                    ),
                  ),
                ]),
                const SizedBox(height: 8),
                const Text('Tip: try MYOD-RX-2001-7K4M-9Q2P (valid), MYOD-RX-2003-EXPD-0000 (expired), or any random value (invalid).', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
              ]),
            ),
          ),
          const SizedBox(height: 16),
          if (_message != null) _ResultBanner(result: _result!, message: _message!),
          if (_rx != null) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text('Prescription ${_rx!.id}', style: Theme.of(context).textTheme.titleLarge)),
                    StatusChip.prescription(_rx!.status),
                  ]),
                  const SizedBox(height: 12),
                  Wrap(spacing: 24, runSpacing: 8, children: [
                    _kv('Patient', _rx!.patientName),
                    _kv('Prescriber', _rx!.prescriberName),
                    _kv('Pharmacy', _rx!.pharmacyName),
                    _kv('Issued', DateFormat('MMM d, yyyy HH:mm').format(_rx!.issuedAt)),
                    _kv('Expires', DateFormat('MMM d, yyyy HH:mm').format(_rx!.expiresAt)),
                  ]),
                  const SizedBox(height: 12),
                  const Divider(),
                  const SizedBox(height: 8),
                  const Text('Medications', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  for (final m in _rx!.medications)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Icon(Icons.medication_outlined, size: 18, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Expanded(child: Text('${m.name} ${m.strength} — ${m.dose}, ${m.frequency}, ${m.duration} (Qty: ${m.quantity})', style: const TextStyle(fontSize: 13))),
                      ]),
                    ),
                  const SizedBox(height: 12),
                  if (_result == 'valid')
                    ElevatedButton.icon(onPressed: _dispense, icon: const Icon(Icons.check_circle_outline), label: const Text('Confirm dispensing'))
                  else
                    const Text('Dispensing is disabled because the token is not valid.', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                ]),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _kv(String k, String v) => SizedBox(width: 240, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(k, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
        const SizedBox(height: 2),
        Text(v, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
      ]));
}

class _ResultBanner extends StatelessWidget {
  final String result;
  final String message;
  const _ResultBanner({required this.result, required this.message});

  @override
  Widget build(BuildContext context) {
    final (color, bg, icon, label) = switch (result) {
      'valid' => (AppColors.success, AppColors.successBg, Icons.check_circle, 'Valid'),
      'expired' => (AppColors.danger, AppColors.dangerBg, Icons.schedule_outlined, 'Expired'),
      'redeemed' => (AppColors.info, AppColors.infoBg, Icons.task_alt, 'Already redeemed'),
      _ => (AppColors.danger, AppColors.dangerBg, Icons.cancel_outlined, 'Invalid'),
    };
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10), border: Border.all(color: color.withValues(alpha: 0.25))),
      child: Row(children: [
        Icon(icon, color: color),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w700)),
          Text(message, style: TextStyle(color: color.withValues(alpha: 0.9), fontSize: 13)),
        ])),
      ]),
    );
  }
}
