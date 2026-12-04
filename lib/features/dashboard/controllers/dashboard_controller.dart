import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:rafeek_app/features/dashboard/domain/models/dashboard_summary_model.dart';
import 'package:rafeek_app/features/dashboard/domain/repositories/dashboard_repositories_interface.dart';

class DashboardController extends GetxController {
  final DashboardRepositoriesInterface dashboardRepository;

  DashboardController({required this.dashboardRepository});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isUpdatingWater = false;
  bool get isUpdatingWater => _isUpdatingWater;

  DashboardSummaryModel? _summary;
  DashboardSummaryModel? get summary => _summary;

  // Calories
  int get calorieGoal => _summary?.calories.goal ?? 0;
  int get consumedCalories => _summary?.calories.consumed ?? 0;
  int get remainingCalories => _summary?.calories.remaining ?? 0;

  double get calorieProgress {
    if (calorieGoal <= 0) return 0.0;
    return (consumedCalories / calorieGoal).clamp(0.0, 1.0);
  }

  // Nutrition - Protein
  int get consumedProtein => _summary?.macros.protein.consumed ?? 0;
  int get proteinGoal => _summary?.macros.protein.goal ?? 0;

  double get proteinProgress => progress(consumedProtein, proteinGoal);

  // Nutrition - Carbs
  int get consumedCarbs => _summary?.macros.carbs.consumed ?? 0;
  int get carbsGoal => _summary?.macros.carbs.goal ?? 0;

  double get carbsProgress => progress(consumedCarbs, carbsGoal);

  // Nutrition - Fat
  int get consumedFat => _summary?.macros.fat.consumed ?? 0;
  int get fatGoal => _summary?.macros.fat.goal ?? 0;

  double get fatProgress => progress(consumedFat, fatGoal);

  // User
  String get userName => _summary?.user.name ?? '';
  int get unreadNotifications => _summary?.user.unreadNotifications ?? 0;

  // Plan
  String get systemType => _summary?.plan.systemType ?? '';
  String get systemTypeLabel => _summary?.plan.systemTypeLabel ?? '';
  int get mealsLogged => _summary?.plan.mealsLogged ?? 0;
  int get mealsTotal => _summary?.plan.mealsTotal ?? 0;

  // Assumes the API returns a fraction between 0 and 1.
  // If the API returns 75 for 75%, divide by 100 here.
  double get planPercent => progress((_summary?.plan.percent ?? 0) / 100, 1);

  // Meals
  List<MealModel> get meals => _summary?.meals ?? [];

  // Water
  int get waterCups => _summary?.water.cups ?? 0;
  int get waterGoal => _summary?.water.goal ?? 0;

  double get waterProgress => progress(waterCups, waterGoal);

  // Injection
  bool get usesWeightLossInjections =>
      _summary?.injection.usesWeightLossInjections ?? false;

  bool get injectionTakenToday => _summary?.injection.takenOnDate ?? false;

  DateTime? get lastTakenAt => _summary?.injection.lastTakenAt;

  double? get lastDose => _summary?.injection.lastDose;

  @override
  void onInit() {
    super.onInit();
    getDashboardSummary();
  }

  double progress(num value, num goal) {
    if (goal <= 0) return 0.0;
    return (value / goal).clamp(0.0, 1.0);
  }

  Future<void> getDashboardSummary() async {
    if (_isLoading) return;

    _isLoading = true;
    update();

    try {
      final Response response = await dashboardRepository.getHomeSummary();

      if (response.statusCode == 200 && response.body != null) {
        final body = response.body;

        final dynamic data = body is Map && body.containsKey('data')
            ? body['data']
            : body;

        if (data is Map<String, dynamic>) {
          _summary = DashboardSummaryModel.fromJson(data);
        } else {
          debugPrint('Dashboard API returned an invalid response format.');
        }
      } else {
        debugPrint('Dashboard API error: ${response.statusCode}');
      }
    } catch (e, stackTrace) {
      debugPrint('Error getting dashboard summary: $e');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      _isLoading = false;
      update();
    }
  }

  Future<void> updateWaterIntake({required int cups}) async {
    if (_isUpdatingWater || _summary == null) return;

    final previousCups = _summary!.water.cups;

    // 1. Update UI immediately
    _summary = _summary!.copyWith(water: _summary!.water.copyWith(cups: cups));

    _isUpdatingWater = true;
    update();

    try {
      // 2. Send request to API
      final Response response = await dashboardRepository.updateWaterIntake(
        cups,
      );

      if (response.statusCode != 200) {
        // Rollback if request fails
        _summary = _summary!.copyWith(
          water: _summary!.water.copyWith(cups: previousCups),
        );

        debugPrint('Update water error: ${response.statusCode}');
      }
    } catch (e, stackTrace) {
      // Rollback if an exception occurs
      _summary = _summary!.copyWith(
        water: _summary!.water.copyWith(cups: previousCups),
      );

      debugPrint('Error updating water intake: $e');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      _isUpdatingWater = false;
      update();
    }
  }

  void updateUnreadNotifications(int count) {
    final currentSummary = _summary;

    if (currentSummary == null) return;

    // Replace this with the actual mutable summary storage
    // in your DashboardController if summary is a getter.
    _summary = currentSummary.copyWith(
      user: currentSummary.user.copyWith(
        unreadNotifications: count < 0 ? 0 : count,
      ),
    );

    update();
  }

  void updateInjection({required double dose, required DateTime lastTakenAt}) {
    final currentSummary = _summary;

    if (currentSummary == null) return;

    _summary = currentSummary.copyWith(
      injection: currentSummary.injection.copyWith(
        lastDose: dose,
        lastTakenAt: lastTakenAt,
        takenOnDate: true,
      ),
    );

    update();
  }

  void updateUsesWeightLossInjections(bool enabled) {
    final currentSummary = _summary;

    if (currentSummary == null) return;

    _summary = currentSummary.copyWith(
      injection: currentSummary.injection.copyWith(
        usesWeightLossInjections: enabled,
      ),
    );

    update();
  }

  void addConsumedCalories(int calories) {
    final currentSummary = _summary;

    if (currentSummary == null || calories <= 0) return;

    final currentCalories = currentSummary.calories;

    final newConsumed = currentCalories.consumed + calories;

    final newRemaining = (currentCalories.goal - newConsumed).clamp(
      0,
      currentCalories.goal,
    );

    _summary = currentSummary.copyWith(
      calories: currentCalories.copyWith(
        consumed: newConsumed,
        remaining: newRemaining,
      ),
    );

    update();
  }
}
