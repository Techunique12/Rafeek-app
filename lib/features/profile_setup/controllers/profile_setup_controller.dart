import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:rafeek_app/core/enums/gender_enum.dart';
import 'package:rafeek_app/core/widgets/custom_snackbar_widget.dart';
import 'package:rafeek_app/features/auth/controllers/auth_controller.dart';
import 'package:rafeek_app/features/auth/domain/models/user_model.dart';
import 'package:rafeek_app/features/profile_setup/domain/models/profile_setup_model.dart';
import 'package:rafeek_app/features/profile_setup/domain/repositories/profile_setup_repository_interface.dart';
import 'package:rafeek_app/helper/route_helper.dart';

class ProfileSetupController extends GetxController {
  final ProfileSetupRepositoryInterface profileSetupRepository;

  ProfileSetupController({required this.profileSetupRepository});

  final PageController pageController = PageController();

  final int pageCount = 6;

  int currentPage = 0;

  bool get isFirstPage => currentPage == 0;
  bool get isLastPage => currentPage == pageCount - 1;

  final List<GlobalKey<FormState>> formKeys = List.generate(
    6,
    (_) => GlobalKey<FormState>(),
  );

  final TextEditingController ageController = TextEditingController();

  Gender? gender;

  int height = 170;
  String heightUnit = 'CM';

  double weight = 70;
  String weightUnit = 'KG';

  bool get isWeightInLbs => weightUnit == 'LBS';

  bool usesWeightLossInjections = false;

  String? goalKey;
  String? activityLevel;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  void onPageChanged(int index) {
    if (currentPage == index) return;

    currentPage = index;
    update();
  }

  bool _validateCurrentPage() {
    switch (currentPage) {
      case 0:
        final isFormValid = formKeys[0].currentState?.validate() ?? false;

        if (!isFormValid || gender == null) {
          if (gender == null) {
            showCustomSnackBar('complete_required_data'.tr);
          }
          return false;
        }

        return true;

      case 4:
        if (goalKey == null) {
          showCustomSnackBar('complete_required_data'.tr);
          return false;
        }
        return true;

      case 5:
        if (activityLevel == null) {
          showCustomSnackBar('complete_required_data'.tr);
          return false;
        }
        return true;

      default:
        return true;
    }
  }

  void nextPage() {
    if (_isLoading) return;

    // Validate current page before navigation.
    if (!_validateCurrentPage()) return;

    // Finish profile setup.
    if (isLastPage) {
      finishSetup();
      return;
    }

    pageController.nextPage(
      duration: const Duration(milliseconds: 100),
      curve: Curves.linear,
    );
  }

  void previousPage() {
    if (isFirstPage || _isLoading) return;

    pageController.previousPage(
      duration: const Duration(milliseconds: 100),
      curve: Curves.linear,
    );
  }

  void setGender(Gender value) {
    gender = value;
    update();
  }

  void setHeight(int value) {
    height = value;
    update();
  }

  // Do not call update() while moving the weight scale.
  void setWeight(double value) {
    weight = value;
  }

  void setWeightUnit(bool isLbs) {
    weightUnit = isLbs ? 'LBS' : 'KG';
    update();
  }

  void setUsesWeightLossInjections(bool value) {
    usesWeightLossInjections = value;
    update();
  }

  void setGoal(String goal) {
    goalKey = goal;
    update();
  }

  void setActivityLevel(String value) {
    activityLevel = value;
    update();
  }

  Future<void> finishSetup() async {
    if (_isLoading) return;

    _isLoading = true;
    update();

    try {
      final model = ProfileSetupModel(
        activityLevel: activityLevel!,
        gender: gender!,
        age: int.parse(ageController.text.trim()),
        goal: goalKey!,
        height: height,
        usesWeightLossInjections: usesWeightLossInjections,
        weight: weight,
      );

      final Response response = await profileSetupRepository
          .saveProfileOnboarding(model);

      final int statusCode = response.statusCode ?? 0;

      if (statusCode >= 200 && statusCode < 300) {
        final data = response.body['data'];
        final calories = data['daily_calories'];

        final authController = Get.find<AuthController>();

        authController.updateUser(UserModel.fromJson(data));

        Get.offAllNamed(RouteHelper.calories, arguments: calories);
      } else {
        showCustomSnackBar(response.statusText ?? 'something_went_wrong'.tr);
      }
    } catch (e) {
      debugPrint('Error finish profile setup: $e');
      showCustomSnackBar('something_went_wrong'.tr);
    } finally {
      _isLoading = false;
      update();
    }
  }

  @override
  void onClose() {
    pageController.dispose();
    ageController.dispose();

    super.onClose();
  }
}
