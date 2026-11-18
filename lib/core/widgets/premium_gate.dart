import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/features/auth/controllers/auth_controller.dart';

class PremiumGate extends StatelessWidget {
  final Widget child;
  final Widget? fallback;
  final Widget Function(AuthController controller)? builder;

  const PremiumGate({
    super.key,
    required this.child,
    this.fallback,
    this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AuthController>(
      builder: (controller) {
        if (builder != null) {
          return builder!(controller);
        }

        return controller.isPremium
            ? child
            : fallback ?? const SizedBox.shrink();
      },
    );
  }
}
