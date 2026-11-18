import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:rafeek_app/features/onboarding/controllers/onboarding_controller.dart';
import 'package:rafeek_app/features/onboarding/widgets/onboarding_bottom_actions.dart';
import 'package:rafeek_app/features/onboarding/widgets/onboarding_page.dart';
import 'package:rafeek_app/util/images.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  bool _isFirstAnimationFinished = false;
  bool _showBottomActions = false;

  void _onFirstPageAnimationFinished() {
    if (_isFirstAnimationFinished) return;

    setState(() {
      _isFirstAnimationFinished = true;
      _showBottomActions = true;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    precacheImage(AssetImage(Images.onboarding1), context);

    precacheImage(AssetImage(Images.onboarding2), context);

    precacheImage(AssetImage(Images.onboarding3), context);
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<OnboardingController>(
      builder: (controller) {
        return Scaffold(
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerFloat,

          floatingActionButton: _showBottomActions
              ? OnboardingBottomActions(controller: controller)
              : null,

          body: PageView(
            controller: controller.pageController,
            physics: const NeverScrollableScrollPhysics(),
            onPageChanged: controller.onPageChanged,
            children: [
              OnboardingPage(
                coverImage: Images.onboarding1,
                title: 'onboarding_title_1'.tr,
                animateLogo: !_isFirstAnimationFinished,
                onAnimationFinished: _onFirstPageAnimationFinished,
              ),

              OnboardingPage(
                coverImage: Images.onboarding2,
                title: 'onboarding_title_2'.tr,
                animateLogo: false,
              ),

              OnboardingPage(
                coverImage: Images.onboarding3,
                title: 'onboarding_title_3'.tr,
                lastPage: true,
                animateLogo: false,
              ),
            ],
          ),
        );
      },
    );
  }
}
