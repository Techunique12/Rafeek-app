import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:rafeek_app/features/companion/screens/companion_screen.dart';
import 'package:rafeek_app/features/dashboard/controllers/dashboard_controller.dart';
import 'package:rafeek_app/features/dashboard/screens/dashboard_screen.dart';
import 'package:rafeek_app/features/log/screens/log_screen.dart';
import 'package:rafeek_app/features/navigation/controllers/navigation_controller.dart';
import 'package:rafeek_app/features/navigation/widgets/custom_bottom_nav_bar.dart';
import 'package:rafeek_app/features/profile/screens/profile_screen.dart';
import 'package:rafeek_app/features/progress/screens/progress_screen.dart';

class MainNavigationScreen extends GetView<NavigationController> {
  const MainNavigationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<NavigationController>(
      builder: (controller) {
        return PopScope(
          canPop: controller.currentIndex == 0,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;

            controller.changeTabIndex(0);
          },
          child: Scaffold(
            body: IndexedStack(
              index: controller.currentIndex,
              children: [
                const DashboardScreen(),
                if (controller.visitedTabs.contains(1))
                  const LogScreen()
                else
                  const SizedBox.shrink(),
                if (controller.visitedTabs.contains(2))
                  const CompanionScreen()
                else
                  const SizedBox.shrink(),
                if (controller.visitedTabs.contains(3))
                  const ProgressScreen()
                else
                  const SizedBox.shrink(),
                if (controller.visitedTabs.contains(4))
                  const ProfileScreen()
                else
                  const SizedBox.shrink(),
              ],
            ),
            bottomNavigationBar: GetBuilder<DashboardController>(
              builder: (dashboardController) {
                if (!dashboardController.initialized ||
                    dashboardController.isLoading) {
                  return const SizedBox.shrink();
                }

                return CustomBottomNavBar(
                  currentIndex: controller.currentIndex,
                  onTap: controller.changeTabIndex,
                );
              },
            ),
          ),
        );
      },
    );
  }
}
