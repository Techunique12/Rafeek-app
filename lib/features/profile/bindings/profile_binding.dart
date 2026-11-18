import 'package:get/get.dart';
import 'package:rafeek_app/api/api_client.dart';
import 'package:rafeek_app/features/auth/controllers/auth_controller.dart';
import 'package:rafeek_app/features/profile/controllers/profile_controller.dart';
import 'package:rafeek_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:rafeek_app/features/profile/domain/repositories/profile_repository_interface.dart';

class ProfileBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProfileRepositoryInterface>(
      () => ProfileRepository(apiClient: Get.find<ApiClient>()),
    );
    Get.lazyPut<ProfileController>(
      () => ProfileController(
        authController: Get.find<AuthController>(),
        profileRepository: Get.find<ProfileRepositoryInterface>(),
      ),
    );
  }
}
