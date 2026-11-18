import 'package:get/get.dart';
import 'package:rafeek_app/api/api_client.dart';
import 'package:rafeek_app/features/progress/controllers/progress_controller.dart';
import 'package:rafeek_app/features/progress/domain/repositories/progress_repository.dart';
import 'package:rafeek_app/features/progress/domain/repositories/progress_repository_interface.dart';

class ProgressBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProgressRepositoryInterface>(
      () => ProgressRepository(apiClient: Get.find<ApiClient>()),
    );
    Get.lazyPut<ProgressController>(
      () => ProgressController(
        progressRepository: Get.find<ProgressRepositoryInterface>(),
      ),
    );
  }
}
