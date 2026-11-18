import 'package:get/get.dart';
import 'package:rafeek_app/api/api_client.dart';
import 'package:rafeek_app/features/profile_setup/controllers/profile_setup_controller.dart';
import 'package:rafeek_app/features/profile_setup/domain/repositories/profile_setup_repository.dart';
import 'package:rafeek_app/features/profile_setup/domain/repositories/profile_setup_repository_interface.dart';

class ProfileSetupBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProfileSetupRepositoryInterface>(
      () => ProfileSetupRepository(apiClient: Get.find<ApiClient>()),
    );

    Get.lazyPut<ProfileSetupController>(
      () => ProfileSetupController(
        profileSetupRepository: Get.find<ProfileSetupRepositoryInterface>(),
      ),
    );
  }
}
