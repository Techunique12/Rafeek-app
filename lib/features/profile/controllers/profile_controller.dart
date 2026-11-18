import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:rafeek_app/core/widgets/custom_snackbar_widget.dart';
import 'package:rafeek_app/features/auth/controllers/auth_controller.dart';
import 'package:rafeek_app/features/auth/domain/models/user_model.dart';
import 'package:rafeek_app/features/navigation/controllers/navigation_controller.dart';
import 'package:rafeek_app/features/profile/domain/repositories/profile_repository_interface.dart';

class ProfileController extends GetxController {
  final AuthController authController;
  final ProfileRepositoryInterface profileRepository;

  ProfileController({
    required this.profileRepository,
    required this.authController,
  });

  bool _isUpdating = false;
  bool get isUpdating => _isUpdating;

  final TextEditingController dailyCaloriesController = TextEditingController();

  final FocusNode dailyCaloriesFocusNode = FocusNode();

  double? _lastSavedCalories;

  bool _isUpdatingDailyCalories = false;
  bool get isUpdatingDailyCalories => _isUpdatingDailyCalories;

  @override
  void onInit() {
    super.onInit();

    _initializeDailyCalories();

    dailyCaloriesFocusNode.addListener(_onDailyCaloriesFocusChanged);
  }

  @override
  void onClose() {
    dailyCaloriesFocusNode.removeListener(_onDailyCaloriesFocusChanged);

    dailyCaloriesController.dispose();
    dailyCaloriesFocusNode.dispose();

    super.onClose();
  }

  void _scheduleRelatedPagesRefresh() {
    if (!Get.isRegistered<NavigationController>()) return;

    Get.find<NavigationController>().scheduleRelatedPagesRefresh(
      dashboard: true,
      progress: true,
    );
  }

  Future<void> updateProfile(UserModel user) async {
    if (_isUpdating) return;

    _isUpdating = true;
    update();

    try {
      final Response response = await profileRepository.updateProfile(user);

      final int statusCode = response.statusCode ?? 0;

      if (statusCode >= 200 && statusCode < 300) {
        final data = response.body['data'];

        if (data is Map<String, dynamic>) {
          authController.updateUser(UserModel.fromJson(data));
        }

        _initializeDailyCalories();

        showCustomSnackBar('profile_updated_successfully'.tr, isError: false);

        _scheduleRelatedPagesRefresh();
      } else {
        debugPrint('Update profile error: $statusCode');
      }
    } catch (e, stackTrace) {
      debugPrint('Error updating profile: $e');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      _isUpdating = false;
      update();
    }
  }

  Future<void> updateGoal(String goal) async {
    final currentUser = authController.user;

    if (_isUpdating || currentUser == null) return;

    final UserModel previousUser = currentUser;

    // Optimistic update.
    authController.updateUser(previousUser.copyWith(goal: goal));

    _isUpdating = true;
    update();

    try {
      final Response response = await profileRepository.updateGoal(goal);

      final int statusCode = response.statusCode ?? 0;

      if (statusCode >= 200 && statusCode < 300) {
        final data = response.body['data'];

        if (data is Map<String, dynamic>) {
          authController.updateUser(UserModel.fromJson(data));
        }

        _initializeDailyCalories();

        _scheduleRelatedPagesRefresh();
      } else {
        authController.updateUser(previousUser);
      }
    } catch (e, stackTrace) {
      authController.updateUser(previousUser);

      debugPrint('Error updating goal: $e');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      _isUpdating = false;
      update();
    }
  }

  void _onDailyCaloriesFocusChanged() {
    if (!dailyCaloriesFocusNode.hasFocus) {
      updateDailyCalories();
    }
  }

  Future<void> updateDailyCalories() async {
    final double? calories = double.tryParse(
      dailyCaloriesController.text.trim(),
    );

    if (calories == null ||
        !calories.isFinite ||
        calories <= 0 ||
        calories == _lastSavedCalories ||
        _isUpdatingDailyCalories ||
        authController.user == null) {
      return;
    }

    _isUpdatingDailyCalories = true;
    update();

    try {
      final Response response = await profileRepository.updateDailyCalorie(
        calories,
      );

      final int statusCode = response.statusCode ?? 0;

      if (statusCode >= 200 && statusCode < 300) {
        final data = response.body['data'];

        if (data is Map<String, dynamic>) {
          authController.updateUser(UserModel.fromJson(data));
        }

        _lastSavedCalories = calories;

        showCustomSnackBar(
          'daily_calorie_updated_successfully'.tr,
          isError: false,
        );

        _scheduleRelatedPagesRefresh();
      }
    } catch (e, stackTrace) {
      debugPrint('Error updating daily calories: $e');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      _isUpdatingDailyCalories = false;
      update();
    }
  }

  void _initializeDailyCalories() {
    final double? currentCalories = authController.user?.dailyCalories;

    dailyCaloriesController.text = currentCalories?.toString() ?? '';

    _lastSavedCalories = currentCalories;
  }
}
