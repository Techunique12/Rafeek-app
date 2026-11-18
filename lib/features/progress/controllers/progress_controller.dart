import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:rafeek_app/core/widgets/custom_snackbar_widget.dart';
import 'package:rafeek_app/features/navigation/controllers/navigation_controller.dart';
import 'package:rafeek_app/features/progress/domain/models/progress_statistics_model.dart';
import 'package:rafeek_app/features/progress/domain/repositories/progress_repository_interface.dart';

class ProgressController extends GetxController {
  final ProgressRepositoryInterface progressRepository;

  ProgressController({required this.progressRepository});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _logWeightLoading = false;
  bool get logWeightLoading => _logWeightLoading;

  ProgressStatisticsModel? _progressStatistics;
  ProgressStatisticsModel? get progressStatistics => _progressStatistics;

  final TextEditingController weightController = TextEditingController();

  String _selectedRange = 'week';
  String get selectedRange => _selectedRange;

  @override
  void onInit() {
    super.onInit();
    getProgressStatistics();
  }

  Future<void> getProgressStatistics({String? range}) async {
    if (_isLoading) return;

    if (range != null) {
      _selectedRange = range;
    }

    _isLoading = true;
    update();

    try {
      final Response response = await progressRepository.getProgressStatistics(
        range: _selectedRange,
      );

      final int statusCode = response.statusCode ?? 0;

      if (statusCode >= 200 && statusCode < 300) {
        _progressStatistics = ProgressStatisticsModel.fromJson(response.body);
      } else {
        debugPrint('Get progress statistics failed: $statusCode');
      }
    } catch (e, stackTrace) {
      debugPrint('Error getting progress statistics: $e');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      _isLoading = false;
      update();
    }
  }

  void _scheduleRelatedTabsRefresh() {
    if (!Get.isRegistered<NavigationController>()) return;

    Get.find<NavigationController>().scheduleRelatedPagesRefresh(
      dashboard: true,
      profile: true,
    );
  }

  Future<void> logTodayWeight() async {
    if (_logWeightLoading) return;

    final double? weight = double.tryParse(weightController.text.trim());

    if (weight == null || !weight.isFinite || weight <= 0) {
      return;
    }

    _logWeightLoading = true;
    update();

    try {
      final Response response = await progressRepository.logTodayWeight(weight);

      final int statusCode = response.statusCode ?? 0;

      if (statusCode >= 200 && statusCode < 300) {
        weightController.clear();

        // Refresh Progress statistics immediately.
        await getProgressStatistics(range: _selectedRange);

        // Refresh related tabs immediately if active,
        // or when the user opens them.
        _scheduleRelatedTabsRefresh();

        showCustomSnackBar('weight_logged_successfully'.tr, isError: false);
      } else {
        debugPrint('Log weight failed: $statusCode');
      }
    } catch (e, stackTrace) {
      debugPrint('Error logging today weight: $e');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      _logWeightLoading = false;
      update();
    }
  }

  @override
  void onClose() {
    weightController.dispose();
    super.onClose();
  }
}
