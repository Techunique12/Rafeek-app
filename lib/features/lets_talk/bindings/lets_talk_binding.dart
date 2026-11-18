import 'package:get/get.dart';
import 'package:rafeek_app/api/api_client.dart';
import 'package:rafeek_app/core/food/domain/repositories/food_repository_interface.dart';

import 'package:rafeek_app/features/lets_talk/controllers/lets_talk_controller.dart';
import 'package:rafeek_app/features/lets_talk/domain/repositories/lets_talk_repository.dart';
import 'package:rafeek_app/features/lets_talk/domain/repositories/lets_talk_repository_interface.dart';

class LetsTalkBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LetsTalkRepositoryInterface>(
      () => LetsTalkRepository(apiClient: Get.find<ApiClient>()),
    );

    Get.lazyPut<LetsTalkController>(
      () => LetsTalkController(
        repository: Get.find<LetsTalkRepositoryInterface>(),
        foodRepository: Get.find<FoodRepositoryInterface>(),
      ),
    );
  }
}
