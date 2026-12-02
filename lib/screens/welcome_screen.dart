import 'package:flutter/material.dart';

import '../models/restaurant_models.dart';
import '../shared/app_sizer.dart';
import 'welcome/welcome_brand_header.dart';
import 'welcome/welcome_footer.dart';
import 'welcome/welcome_profile_card.dart';

/// Mantiene el perfil seleccionado y compone las secciones de bienvenida.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key, required this.roles, required this.onEnter});

  final List<UserRole> roles;
  final ValueChanged<UserRole> onEnter;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  late UserRole _selectedRole = widget.roles.first;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xff10263d), Color(0xff203d55), Color(0xff101f31)],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(AppSizer.w(24).clamp(24, 40).toDouble()),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 850),
              child: Column(
                children: [
                  const WelcomeBrandHeader(),
                  SizedBox(height: AppSizer.h(36)),
                  WelcomeProfileCard(
                    roles: widget.roles,
                    selectedRole: _selectedRole,
                    onRoleSelected: (role) =>
                        setState(() => _selectedRole = role),
                    onEnter: () => widget.onEnter(_selectedRole),
                    compact: compact,
                  ),
                  SizedBox(height: AppSizer.h(22)),
                  const WelcomeFooter(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
