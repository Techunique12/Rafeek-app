import 'package:get/get.dart';
import 'package:rafeek_app/api/api_client.dart';
import 'package:rafeek_app/features/injection/controllers/injection_controller.dart';
import 'package:rafeek_app/features/injection/domain/repositories/injection_repository.dart';
import 'package:rafeek_app/features/injection/domain/repositories/injection_repository_interface.dart';

class InjectionBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<InjectionRepositoryInterface>(
      () => InjectionRepository(apiClient: Get.find<ApiClient>()),
      fenix: true,
    );

    Get.lazyPut<InjectionController>(
      () => InjectionController(
        injectionRepository: Get.find<InjectionRepositoryInterface>(),
      ),
      fenix: true,
    );
  }
}
