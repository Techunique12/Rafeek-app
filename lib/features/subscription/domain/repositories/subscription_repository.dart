import 'package:get/get_connect/http/src/response/response.dart';
import 'package:rafeek_app/api/api_client.dart';
import 'package:rafeek_app/features/subscription/domain/repositories/subscription_repository_interface.dart';
import 'package:rafeek_app/util/app_constants.dart';

class SubscriptionRepository implements SubscriptionRepositoryInterface {
  final ApiClient apiClient;
  SubscriptionRepository({required this.apiClient});

  @override
  Future<Response> getSubscriptionPlans() {
    return apiClient.getData(AppConstants.subscription, handleError: false);
  }

  @override
  Future<Response> startFreeTrial(String plan) {
    return apiClient.postData(AppConstants.subscriptionTrial, {'plan': plan});
  }

  @override
  Future<Response> cancelFreeTrial() {
    return apiClient.deleteData(AppConstants.subscriptionTrial);
  }
}
