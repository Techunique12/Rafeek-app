import 'package:get/get.dart';
import 'package:rafeek_app/api/api_client.dart';
import 'package:rafeek_app/features/subscription/controllers/subscription_controller.dart';
import 'package:rafeek_app/features/subscription/domain/repositories/subscription_repository.dart';
import 'package:rafeek_app/features/subscription/domain/repositories/subscription_repository_interface.dart';

class SubscriptionBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SubscriptionRepositoryInterface>(
      () => SubscriptionRepository(apiClient: Get.find<ApiClient>()),
    );
    Get.lazyPut<SubscriptionController>(
      () => SubscriptionController(
        subscriptionRepository: Get.find<SubscriptionRepositoryInterface>(),
      ),
    );
  }
}
