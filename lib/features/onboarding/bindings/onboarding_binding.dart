import 'package:get/get.dart';
import 'package:rafeek_app/api/api_client.dart';
import 'package:rafeek_app/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:rafeek_app/features/onboarding/domain/repositories/onboarding_repository_interface.dart';

import '../controllers/onboarding_controller.dart';

class OnboardingBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OnboardingRepositoryInterface>(
      () => OnboardingRepository(apiClient: Get.find<ApiClient>()),
    );
    Get.lazyPut<OnboardingController>(
      () => OnboardingController(
        onboardingRepository: Get.find<OnboardingRepositoryInterface>(),
      ),
    );
  }
}
