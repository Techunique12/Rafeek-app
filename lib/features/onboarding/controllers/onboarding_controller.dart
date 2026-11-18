import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:rafeek_app/features/onboarding/domain/repositories/onboarding_repository_interface.dart';
import 'package:rafeek_app/helper/route_helper.dart';

class OnboardingController extends GetxController {
  final OnboardingRepositoryInterface onboardingRepository;

  OnboardingController({required this.onboardingRepository});

  late final PageController pageController;

  final RxInt currentPage = 0.obs;

  final int pageCount = 3;

  bool get isFirstPage => currentPage.value == 0;

  bool get isLastPage => currentPage.value == pageCount - 1;

  @override
  void onInit() {
    super.onInit();
    pageController = PageController();
  }

  void onPageChanged(int index) {
    if (isClosed || currentPage.value == index) return;

    currentPage.value = index;
    update();
  }

  void nextPage() {
    if (isClosed || !pageController.hasClients || isLastPage) return;

    pageController.nextPage(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
    );
  }

  void previousPage() {
    if (isClosed || !pageController.hasClients || isFirstPage) return;

    pageController.previousPage(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
    );
  }

  void skip() {
    finishOnboarding();
  }

  void finishOnboarding() {
    if (isClosed) return;

    onboardingRepository.completeOnboarding();
    Get.offAllNamed(RouteHelper.login);
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
