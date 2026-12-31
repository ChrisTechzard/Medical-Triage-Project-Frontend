import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

class PatientHomeScreen extends ConsumerWidget {
  const PatientHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final name = (user?.name ?? 'there').split(' ').first;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Hello, $name', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 6),
          Text('How can we support your health today?', style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 20),
          Wrap(spacing: 12, runSpacing: 12, children: [
            _ActionCard(icon: Icons.health_and_safety_outlined, title: 'Guided care', subtitle: 'Check symptoms and get guidance', onTap: () => context.go('/patient/care')),
            _ActionCard(icon: Icons.medication_outlined, title: 'My meds', subtitle: 'Prescriptions and refills', onTap: () => context.go('/patient/meds')),
            _ActionCard(icon: Icons.videocam_outlined, title: 'Video', subtitle: 'Talk to a clinician', onTap: () => _showInfo(context, 'Video consultation', 'Video consultation is not connected to a real provider in this build. No call is started.')),
            _ActionCard(icon: Icons.refresh_rounded, title: 'Refill', subtitle: 'Request a prescription refill', onTap: () => _showInfo(context, 'Prescription refill', 'Prescription refill requests are not connected to a backend in this demo build. No refill request was submitted.')),
            _ActionCard(icon: Icons.account_balance_wallet_outlined, title: 'MoMo', subtitle: 'Mobile Money payments', onTap: () => _showInfo(context, 'Mobile Money payments', 'Mobile Money payment integration is not connected in this demo build. No transaction is processed.')),
            _ActionCard(icon: Icons.call_outlined, title: 'Call', subtitle: 'Speak with care support', iconColor: AppColors.error, onTap: () => _showInfo(context, 'Call', 'Call functionality is not connected in this demo build. No call was placed.')),
          ]),
          const SizedBox(height: 24),
          Text('Quick access', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Card(
            child: Column(children: [
              ListTile(leading: const Icon(Icons.receipt_long_outlined, color: AppColors.primary), title: const Text('View prescriptions'), subtitle: const Text('See your active prescriptions and tokens'), trailing: const Icon(Icons.chevron_right), onTap: () => context.go('/patient/meds')),
              const Divider(height: 1),
              ListTile(leading: const Icon(Icons.local_shipping_outlined, color: AppColors.primary), title: const Text('Track delivery'), subtitle: const Text('Follow your medication delivery status'), trailing: const Icon(Icons.chevron_right), onTap: () => context.go('/patient/deliveries')),
              const Divider(height: 1),
              ListTile(leading: const Icon(Icons.person_outline, color: AppColors.primary), title: const Text('Medical profile'), subtitle: const Text('Review your health information'), trailing: const Icon(Icons.chevron_right), onTap: () => context.go('/patient/profile')),
            ]),
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(12)),
            child: const Text('Important: My OD provides guidance and supports remote triage. It does not replace emergency care or provide a definitive medical diagnosis.', style: TextStyle(color: AppColors.primaryDark, fontSize: 13)),
          ),
        ],
      ),
    );
  }

  void _showInfo(BuildContext context, String title, String message) {
    showDialog(context: context, builder: (_) => AlertDialog(title: Text(title), content: Text(message), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))]));
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? iconColor;
  const _ActionCard({required this.icon, required this.title, required this.subtitle, required this.onTap, this.iconColor});
  @override
  Widget build(BuildContext context) {
    final color = iconColor ?? AppColors.primary;
    return SizedBox(
      width: 170,
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(width: 42, height: 42, decoration: BoxDecoration(color: color.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: color)),
              const SizedBox(height: 12),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.onSurface)),
              const SizedBox(height: 4),
              Text(subtitle, style: const TextStyle(fontSize: 13, color: AppColors.onSurfaceVariant)),
            ]),
          ),
        ),
      ),
    );
  }
}
