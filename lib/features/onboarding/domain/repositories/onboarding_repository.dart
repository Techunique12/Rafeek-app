import 'package:rafeek_app/api/api_client.dart';
import 'package:rafeek_app/features/onboarding/domain/repositories/onboarding_repository_interface.dart';
import 'package:rafeek_app/util/app_constants.dart';

class OnboardingRepository implements OnboardingRepositoryInterface {
  final ApiClient apiClient;
  OnboardingRepository({required this.apiClient});

  @override
  Future<void> completeOnboarding() async {
    await apiClient.sharedPreferences.setBool(
      AppConstants.onboardingCompleted,
      true,
    );
  }

  @override
  bool isOnboardingComplete() {
    return apiClient.sharedPreferences.getBool(
          AppConstants.onboardingCompleted,
        ) ??
        false;
  }
}
