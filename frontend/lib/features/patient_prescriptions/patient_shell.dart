import 'package:flutter/material.dart';
import '../../core/widgets/role_shell.dart';

class PatientShell extends StatelessWidget {
  final Widget child;
  const PatientShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return RoleShell(
      title: 'Patient',
      items: const [
        NavItem(label: 'Home', icon: Icons.home_outlined, route: '/patient/home'),
        NavItem(label: 'Care', icon: Icons.medical_services_outlined, route: '/patient/care'),
        NavItem(label: 'Meds', icon: Icons.medication_outlined, route: '/patient/meds'),
        NavItem(label: 'Profile', icon: Icons.person_outline, route: '/patient/profile'),
      ],
      child: child,
    );
  }
}
