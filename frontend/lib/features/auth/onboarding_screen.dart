import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/theme/app_colors.dart';
import 'widgets/onboarding_illustrations.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});
  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  final _pages = const [
    _OnboardingData(
      title: 'Care in minutes,\nwherever you are',
      description: 'Connect with licensed doctors by video or chat in minutes — no waiting rooms, no long queues.',
    ),
    _OnboardingData(
      title: 'Guided symptom\nchecks, anytime',
      description: 'Answer a few quick questions to get clear next steps and be matched with the right doctor for your symptoms.',
    ),
    _OnboardingData(
      title: 'Prescriptions\nbrought to your door',
      description: 'Receive digital prescriptions, lab requests, and same-day pharmacy delivery straight to your home.',
    ),
  ];

  void _complete() {
    ref.read(mockStoreProvider).completeOnboarding();
    context.go('/login');
  }

  void _next() {
    if (_index < _pages.length - 1) {
      _controller.nextPage(duration: const Duration(milliseconds: 280), curve: Curves.easeOut);
    } else {
      _complete();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _index == _pages.length - 1;
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Row(
                children: [
                  Row(children: [
                    Container(width: 32, height: 32, decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.local_hospital_rounded, color: Colors.white, size: 18)),
                    const SizedBox(width: 8),
                    Text('My OD', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700)),
                  ]),
                  const Spacer(),
                  TextButton(onPressed: _complete, child: const Text('Skip')),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) => _Page(data: _pages[i], index: i),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_pages.length, (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _index == i ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _index == i ? AppColors.primary : AppColors.border,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      )),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _next,
                        child: Text(isLast ? 'Get Started' : 'Next'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (_index > 0)
                      TextButton(
                        onPressed: () => _controller.previousPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut),
                        child: const Text('Back'),
                      )
                    else
                      const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingData {
  final String title;
  final String description;
  const _OnboardingData({required this.title, required this.description});
}

class _Page extends StatelessWidget {
  final _OnboardingData data;
  final int index;
  const _Page({required this.data, required this.index});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: (constraints.maxHeight - 32).clamp(0.0, double.infinity)),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: OnboardingIllustration(index: index),
                ),
                const SizedBox(height: 36),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    children: [
                      Text(data.title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineLarge?.copyWith(height: 1.15)),
                      const SizedBox(height: 14),
                      Text(data.description, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.onSurfaceVariant, height: 1.6)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
