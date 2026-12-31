import 'package:flutter/material.dart';
import '../../core/widgets/role_shell.dart';

class PharmacyShell extends StatelessWidget {
  final Widget child;
  const PharmacyShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return RoleShell(
      title: 'Pharmacy Console',
      items: const [
        NavItem(label: 'Dashboard', icon: Icons.dashboard_outlined, route: '/pharmacy/dashboard'),
        NavItem(label: 'Verify Token', icon: Icons.verified_outlined, route: '/pharmacy/verify'),
        NavItem(label: 'Deliveries', icon: Icons.local_shipping_outlined, route: '/pharmacy/deliveries'),
      ],
      child: child,
    );
  }
}
