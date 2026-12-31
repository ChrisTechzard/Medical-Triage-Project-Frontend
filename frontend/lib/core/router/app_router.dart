import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/not_authorized_screen.dart';
import '../../features/auth/onboarding_screen.dart';
import '../../features/auth/register_screen.dart';
import '../../features/auth/medical_profile_screen.dart';
import '../../features/auth/splash_screen.dart';
import '../../features/gp_dashboard/gp_shell.dart';
import '../../features/gp_dashboard/gp_dashboard_screen.dart';
import '../../features/gp_dashboard/gp_queue_screen.dart';
import '../../features/consultation/consultation_workspace_screen.dart';
import '../../features/patient_prescriptions/patient_shell.dart';
import '../../features/patient_prescriptions/patient_prescriptions_screen.dart';
import '../../features/patient_prescriptions/patient_prescription_detail_screen.dart';
import '../../features/patient_prescriptions/patient_deliveries_screen.dart';
import '../../features/patient_home/patient_home_screen.dart';
import '../../features/patient_home/patient_care_screen.dart';
import '../../features/patient_home/patient_profile_screen.dart';
import '../../features/pharmacy/pharmacy_shell.dart';
import '../../features/pharmacy/pharmacy_dashboard_screen.dart';
import '../../features/pharmacy/pharmacy_verify_screen.dart';
import '../../features/pharmacy/pharmacy_deliveries_screen.dart';
import '../auth/auth_controller.dart';
import '../../models/user.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  final store = ref.read(mockStoreProvider);
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: store,
    redirect: (context, state) {
      final loc = state.matchedLocation;
      final seen = store.hasSeenOnboarding;
      final user = store.currentUser;
      final loggedIn = user != null;
      final forceIntro = state.uri.queryParameters['intro'] == '1';

      // Splash always allowed (it will route itself) but keep simple
      if (loc == '/splash') return null;

      // Bookmarkable direct link to replay the three intro screens on web.
      if (forceIntro) return loc == '/onboarding' ? null : '/onboarding?intro=1';

      if (!seen && loc != '/onboarding') return '/onboarding';
      if (seen && loc == '/onboarding') return loggedIn ? _homeFor(user.role) : '/login';

      final authRoutes = {'/login', '/register', '/medical-profile', '/onboarding', '/splash', '/not-authorized'};
      final goingAuth = authRoutes.contains(loc);

      if (!loggedIn) return goingAuth ? null : '/login';
      // Allow logged-in users to access register/medical-profile for editing.
      if (loggedIn && loc == '/login') return _homeFor(user.role);

      // Role guard
      if (loc.startsWith('/gp') && user.role != UserRole.gp) return _homeFor(user.role);
      if (loc.startsWith('/pharmacy') && user.role != UserRole.pharmacy) return _homeFor(user.role);
      if (loc.startsWith('/patient') && user.role != UserRole.patient) return _homeFor(user.role);
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (context, state) => const SplashScreen()),
      GoRoute(path: '/onboarding', builder: (context, state) => const OnboardingScreen()),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(path: '/register', builder: (context, state) => const RegisterScreen()),
      GoRoute(path: '/medical-profile', builder: (context, state) => const MedicalProfileScreen()),
      GoRoute(path: '/not-authorized', builder: (context, state) => const NotAuthorizedScreen()),
      ShellRoute(
        builder: (context, state, child) => GpShell(child: child),
        routes: [
          GoRoute(path: '/gp/dashboard', builder: (context, state) => const GpDashboardScreen()),
          GoRoute(path: '/gp/queue', builder: (context, state) => const GpQueueScreen()),
          GoRoute(
            path: '/gp/consultation/:id',
            builder: (context, state) => ConsultationWorkspaceScreen(consultationId: state.pathParameters['id']!),
          ),
        ],
      ),
      ShellRoute(
        builder: (context, state, child) => PharmacyShell(child: child),
        routes: [
          GoRoute(path: '/pharmacy/dashboard', builder: (context, state) => const PharmacyDashboardScreen()),
          GoRoute(path: '/pharmacy/verify', builder: (context, state) => const PharmacyVerifyScreen()),
          GoRoute(path: '/pharmacy/deliveries', builder: (context, state) => const PharmacyDeliveriesScreen()),
        ],
      ),
      ShellRoute(
        builder: (context, state, child) => PatientShell(child: child),
        routes: [
          GoRoute(path: '/patient/home', builder: (context, state) => const PatientHomeScreen()),
          GoRoute(path: '/patient/care', builder: (context, state) => const PatientCareScreen()),
          GoRoute(path: '/patient/meds', builder: (context, state) => const PatientPrescriptionsScreen()),
          GoRoute(path: '/patient/profile', builder: (context, state) => const PatientProfileScreen()),
          GoRoute(path: '/patient/prescriptions', builder: (context, state) => const PatientPrescriptionsScreen()),
          GoRoute(
            path: '/patient/prescriptions/:id',
            builder: (context, state) => PatientPrescriptionDetailScreen(prescriptionId: state.pathParameters['id']!),
          ),
          GoRoute(path: '/patient/deliveries', builder: (context, state) => const PatientDeliveriesScreen()),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(child: Text('Page not found: ${state.uri}')),
    ),
  );
});

String _homeFor(UserRole role) => switch (role) {
      UserRole.gp => '/gp/dashboard',
      UserRole.pharmacy => '/pharmacy/dashboard',
      UserRole.patient => '/patient/home',
      UserRole.admin => '/gp/dashboard',
    };
