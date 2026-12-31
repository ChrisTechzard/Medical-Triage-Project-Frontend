import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

class PatientProfileScreen extends ConsumerWidget {
  const PatientProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final store = ref.watch(mockStoreProvider);
    final profile = store.medicalProfile;
    final reg = store.registrationDraft;

    Widget row(String k, String v) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 160, child: Text(k, style: const TextStyle(fontSize: 13, color: AppColors.onSurfaceVariant))),
        Expanded(child: Text(v.isEmpty ? '—' : v, style: const TextStyle(fontSize: 14, color: AppColors.onSurface, fontWeight: FontWeight.w500))),
      ]),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Profile', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 16),
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            CircleAvatar(radius: 24, backgroundColor: AppColors.primaryLight, child: Text((user?.name.isNotEmpty == true ? user!.name[0] : 'U').toUpperCase(), style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700))),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(user?.name ?? 'Patient', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18)),
              Text(user?.email ?? '', style: const TextStyle(color: AppColors.onSurfaceVariant)),
            ])),
            OutlinedButton(onPressed: () => ref.read(authControllerProvider).logout(), child: const Text('Sign out')),
          ]),
        ]))),
        const SizedBox(height: 16),
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Expanded(child: Text('Account details', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18))), TextButton(onPressed: () => context.go('/register'), child: const Text('Edit'))]),
          row('Full name', (reg['fullName'] ?? user?.name ?? '').toString()),
          row('Email', (reg['email'] ?? user?.email ?? '').toString()),
          row('Phone', (reg['phone'] ?? user?.phone ?? '').toString()),
          row('Date of birth', (reg['dob'] ?? '').toString()),
          row('Ghana Card', (reg['ghanaCard'] ?? '').toString().isEmpty ? '—' : 'Provided (hidden)'),
          row('Insurance card', (reg['insurance'] ?? '').toString().isEmpty ? 'Not provided' : 'Provided (hidden)'),
        ]))),
        const SizedBox(height: 16),
        Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Expanded(child: Text('Medical profile', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18))), TextButton(onPressed: () => context.go('/medical-profile'), child: const Text('Update'))]),
          if (profile.isEmpty)
            const Text('No medical profile saved yet.', style: TextStyle(color: AppColors.onSurfaceVariant))
          else ...[
            row('Biological sex', (profile['biologicalSex'] ?? '').toString()),
            row('Blood group', (profile['bloodGroup'] ?? '').toString()),
            row('Allergies', ((profile['allergies'] as List?)?.join(', ') ?? '')),
            row('Current prescriptions', (profile['currentPrescriptions'] ?? '').toString()),
            row('Medical conditions', ((profile['conditions'] as List?)?.join(', ') ?? '')),
            row('Emergency contact', '${profile['emergencyName'] ?? ''} (${profile['emergencyRelationship'] ?? ''})'),
          ],
        ]))),
        const SizedBox(height: 16),
        const Text('Demo note: this preview uses in-memory data only. Sensitive data must be handled securely via backend in production.', style: TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant)),
      ]),
    );
  }
}
