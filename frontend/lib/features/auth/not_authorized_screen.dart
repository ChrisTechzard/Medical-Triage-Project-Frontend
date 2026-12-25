import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';

class NotAuthorizedScreen extends StatelessWidget {
  const NotAuthorizedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock_outline, size: 40, color: AppColors.danger),
                const SizedBox(height: 12),
                const Text('Not authorized', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                const Text('Your account does not have access to this page.'),
                const SizedBox(height: 16),
                ElevatedButton(onPressed: () => context.go('/login'), child: const Text('Go to sign in')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
