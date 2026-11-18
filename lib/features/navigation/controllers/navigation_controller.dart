import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/features/auth/controllers/auth_controller.dart';
import 'package:rafeek_app/features/dashboard/controllers/dashboard_controller.dart';
import 'package:rafeek_app/features/log/controllers/log_controller.dart';
import 'package:rafeek_app/features/progress/controllers/progress_controller.dart';

class NavigationController extends GetxController {
  int currentIndex = 0;

  final Set<int> visitedTabs = {0};

  // Actions waiting for the user to open their target tabs.
  final Map<int, Future<void> Function()> _pendingActions = {};

  void scheduleTabAction({
    required int tabIndex,
    required Future<void> Function() action,
  }) {
    _pendingActions[tabIndex] = action;

    // Execute immediately if the target tab is already active.
    if (currentIndex == tabIndex) {
      _executePendingAction(tabIndex);
    }
  }

  Future<void> _executePendingAction(int tabIndex) async {
    final action = _pendingActions.remove(tabIndex);

    if (action == null) return;

    try {
      await action();
    } catch (e, stackTrace) {
      debugPrint('Tab $tabIndex refresh error: $e');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  void changeTabIndex(int index) {
    if (index == currentIndex) return;

    currentIndex = index;
    visitedTabs.add(index);

    update();

    _executePendingAction(index);
  }

  // Schedule refreshes for related tabs.
  void scheduleRelatedPagesRefresh({
    bool dashboard = false,
    bool progress = false,
    bool log = false,
    bool profile = false,
  }) {
    if (dashboard) {
      scheduleTabAction(
        tabIndex: 0,
        action: () async {
          if (Get.isRegistered<DashboardController>()) {
            await Get.find<DashboardController>().getDashboardSummary();
          }
        },
      );
    }

    if (log) {
      scheduleTabAction(
        tabIndex: 1,
        action: () async {
          if (Get.isRegistered<LogController>()) {
            await Get.find<LogController>().getTodayLog();
          }
        },
      );
    }

    if (progress) {
      scheduleTabAction(
        tabIndex: 3,
        action: () async {
          if (Get.isRegistered<ProgressController>()) {
            await Get.find<ProgressController>().getProgressStatistics();
          }
        },
      );
    }

    if (profile) {
      scheduleTabAction(
        tabIndex: 4,
        action: () async {
          if (Get.isRegistered<AuthController>()) {
            await Get.find<AuthController>().getMe();
          }
        },
      );
    }
  }

  @override
  void onClose() {
    _pendingActions.clear();
    super.onClose();
  }
}
