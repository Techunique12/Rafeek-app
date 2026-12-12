import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/features/auth/controllers/auth_controller.dart';
import 'package:rafeek_app/features/subscription/domain/models/subscription_model.dart';
import 'package:rafeek_app/features/subscription/domain/repositories/subscription_repository_interface.dart';

class SubscriptionController extends GetxController {
  final SubscriptionRepositoryInterface subscriptionRepository;
  SubscriptionController({required this.subscriptionRepository});

  SubscriptionModel? _subscriptionPlan;
  SubscriptionModel? get subscriptionPlan => _subscriptionPlan;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isActionLoading = false;
  bool get isActionLoading => _isActionLoading;

  @override
  void onInit() {
    super.onInit();
    getSubscriptionPlans();
  }

  Future<void> getSubscriptionPlans() async {
    if (_isLoading) return;

    _isLoading = true;
    update();
    try {
      final Response response = await subscriptionRepository
          .getSubscriptionPlans();

      if (response.statusCode == 200) {
        final data = response.body;

        _subscriptionPlan = SubscriptionModel.fromJson(data);
      }
    } catch (e) {
      debugPrint('Error geting subscription plans: $e');
    } finally {
      _isLoading = false;
      update();
    }
  }

  Future<void> startSubscription({required String plan}) async {
    if (_isActionLoading) return;

    _isActionLoading = true;
    update();
    try {
      final Response response = await subscriptionRepository.startSubscription(
        plan,
      );

      final int statusCode = response.statusCode ?? 0;

      if (statusCode >= 200 && statusCode < 300) {
        if (Get.isRegistered<AuthController>()) {
          final authController = Get.find<AuthController>();

          final oldUser = authController.user;
          final trialEndsAt = response.body['trial_ends_at'];

          if (oldUser != null) {
            authController.updateUser(
              oldUser.copyWith(isPremium: true, trialEndsAt: trialEndsAt),
            );
          }
        }
        Get.close(1);
      }
    } catch (e) {
      debugPrint('Error starting free trial: $e');
    } finally {
      _isActionLoading = false;
      update();
    }
  }

  Future<void> cancelFreeTrial() async {
    if (_isActionLoading) return;

    _isActionLoading = true;
    update();
    try {
      final Response response = await subscriptionRepository.cancelFreeTrial();

      final int statusCode = response.statusCode ?? 0;

      if (statusCode >= 200 && statusCode < 300) {
        if (Get.isRegistered<AuthController>()) {
          final authController = Get.find<AuthController>();

          final oldUser = authController.user;

          if (oldUser != null) {
            authController.updateUser(oldUser.copyWith(isPremium: false));
          }
        }
      }
    } catch (e) {
      debugPrint('Error starting free trial: $e');
    } finally {
      _isActionLoading = false;
      update();
    }
  }
}
