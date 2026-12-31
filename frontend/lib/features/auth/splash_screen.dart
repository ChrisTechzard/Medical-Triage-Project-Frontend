import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/my_od_logo.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});
  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    final store = ref.read(mockStoreProvider);
    // Wait for local demo flags before routing so returning/first-time users
    // are never sent down the wrong path on a slow web storage read.
    await store.load().timeout(const Duration(milliseconds: 600)).catchError((_) {});
    if (!mounted) return;
    Timer(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      _goNext();
    });
  }

  void _goNext() {
    final store = ref.read(mockStoreProvider);
    if (GoRouterState.of(context).uri.queryParameters['intro'] == '1') {
      context.go('/onboarding?intro=1');
      return;
    }
    if (!store.hasSeenOnboarding) {
      context.go('/onboarding');
      return;
    }
    final user = store.currentUser;
    if (user == null) {
      context.go('/login');
      return;
    }
    switch (user.role.name) {
      case 'gp':
        context.go('/gp/dashboard');
        break;
      case 'pharmacy':
        context.go('/pharmacy/dashboard');
        break;
      default:
        context.go('/patient/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const MyOdLogo(size: 88, radius: 26),
              const SizedBox(height: 24),
              Text('My OD', style: Theme.of(context).textTheme.headlineLarge?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text('Care you can trust, anywhere.', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.onSurfaceVariant)),
              const SizedBox(height: 28),
              const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.2, color: AppColors.primary)),
            ],
          ),
        ),
      ),
    );
  }
}
