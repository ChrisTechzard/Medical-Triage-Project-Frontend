import 'package:flutter/material.dart';
import '../../core/widgets/role_shell.dart';

class GpShell extends StatelessWidget {
  final Widget child;
  const GpShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return RoleShell(
      title: 'GP Workspace',
      items: const [
        NavItem(label: 'Dashboard', icon: Icons.dashboard_outlined, route: '/gp/dashboard'),
        NavItem(label: 'Consultation Queue', icon: Icons.list_alt_outlined, route: '/gp/queue'),
      ],
      child: child,
    );
  }
}
