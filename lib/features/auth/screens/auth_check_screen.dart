import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/core/app_options/controllers/app_options_controller.dart';

import 'package:rafeek_app/features/auth/controllers/auth_controller.dart';
import 'package:rafeek_app/features/onboarding/domain/repositories/onboarding_repository_interface.dart';
import 'package:rafeek_app/helper/route_helper.dart';

class AuthCheckScreen extends StatefulWidget {
  const AuthCheckScreen({super.key});

  @override
  State<AuthCheckScreen> createState() => _AuthCheckScreenState();
}

class _AuthCheckScreenState extends State<AuthCheckScreen> {
  double _progress = 0.0;

  Timer? _progressTimer;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkLogin();
    });
  }

  @override
  void dispose() {
    _progressTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text.rich(
          TextSpan(
            text: '${(_progress * 100).round()}',
            children: [
              TextSpan(
                text: '%',
                style: TextStyle(
                  color: Theme.of(context).primaryColor,
                  fontSize: 48.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          style: TextStyle(
            fontSize: 96.sp,
            fontWeight: FontWeight.w800,
            color: Theme.of(context).colorScheme.onSurface,
            letterSpacing: 5,
          ),
        ),
      ),
    );
  }

  Future<void> _checkLogin() async {
    _startProgress();

    final onboardingRepository = Get.find<OnboardingRepositoryInterface>();

    final authController = Get.find<AuthController>();

    if (!onboardingRepository.isOnboardingComplete()) {
      await _completeProgress();

      if (!mounted) return;

      Get.offAllNamed(RouteHelper.onboarding);
      return;
    }

    // Load public app options before authentication check.
    final optionsController = Get.find<AppOptionsController>();

    await optionsController.getOptionsTypes(forceRefresh: true);

    if (!mounted) return;

    final isAuthenticated = await authController.getMe();

    if (!mounted) return;

    if (authController.hasConnectionError) {
      await _completeProgress();

      if (!mounted) return;

      Get.offAllNamed(RouteHelper.noInternet);
      return;
    }

    if (!isAuthenticated) {
      await _completeProgress();

      if (!mounted) return;

      Get.offAllNamed(RouteHelper.login);
      return;
    }

    if (authController.user?.isNewUser == true) {
      await _completeProgress();

      if (!mounted) return;

      Get.offAllNamed(RouteHelper.profileSetup);
      return;
    }

    await _completeProgress();

    if (!mounted) return;

    Get.offAllNamed(RouteHelper.initial);
  }

  void _startProgress() {
    _progressTimer?.cancel();

    _progressTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (!mounted || _progress >= 0.8) {
        timer.cancel();
        return;
      }

      setState(() {
        _progress += _progress < 0.5 ? 0.025 : 0.008;

        if (_progress > 0.8) {
          _progress = 0.8;
        }
      });
    });
  }

  Future<void> _completeProgress() async {
    _progressTimer?.cancel();

    while (mounted && _progress < 1.0) {
      await Future.delayed(const Duration(milliseconds: 20));

      if (!mounted) return;

      setState(() {
        _progress = (_progress + 0.05).clamp(0.0, 1.0);
      });
    }

    await Future.delayed(const Duration(milliseconds: 250));
  }
}
