import 'package:get/get.dart';
import 'package:rafeek_app/api/api_client.dart';
import 'package:rafeek_app/core/food/domain/repositories/food_repository_interface.dart';
import 'package:rafeek_app/features/log/controllers/log_controller.dart';
import 'package:rafeek_app/features/log/domain/repositories/log_repository.dart';
import 'package:rafeek_app/features/log/domain/repositories/log_repository_interface.dart';

class LogBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LogRepositoryInterface>(
      () => LogRepository(apiClient: Get.find<ApiClient>()),
      fenix: true,
    );

    Get.lazyPut<LogController>(
      () => LogController(
        logRepository: Get.find<LogRepositoryInterface>(),
        foodRepository: Get.find<FoodRepositoryInterface>(),
      ),
      fenix: true,
    );
  }
}
