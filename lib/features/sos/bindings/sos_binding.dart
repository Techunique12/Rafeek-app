import 'package:get/get.dart';
import 'package:rafeek_app/api/api_client.dart';
import 'package:rafeek_app/features/sos/domain/repositories/sos_repository.dart';

import '../controllers/sos_controller.dart';
import '../domain/repositories/sos_repository_interface.dart';

class SosBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<SosRepositoryInterface>(
      () => SosRepository(apiClient: Get.find<ApiClient>()),
    );

    Get.lazyPut<SosController>(
      () => SosController(sosRepository: Get.find<SosRepositoryInterface>()),
    );
  }
}
