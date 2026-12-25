import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/theme/app_colors.dart';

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
    // Load persisted demo flags best-effort (do not block navigation in tests).
    unawaited(store.load());
    if (!mounted) return;
    Timer(const Duration(milliseconds: 900), () {
      if (!mounted) return;
      _goNext();
    });
  }

  void _goNext() {
    final store = ref.read(mockStoreProvider);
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
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.18), blurRadius: 24, offset: const Offset(0, 10))],
                ),
                child: const Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(Icons.shield_rounded, color: Colors.white, size: 50),
                    Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(Icons.add_rounded, color: AppColors.primary, size: 24),
                    ),
                  ],
                ),
              ),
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
