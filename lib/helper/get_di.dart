import 'package:get/get.dart';
import 'package:rafeek_app/api/api_client.dart';
import 'package:rafeek_app/core/app_options/controllers/app_options_controller.dart';
import 'package:rafeek_app/core/app_options/domain/reopsitories/app_options_repository.dart';
import 'package:rafeek_app/core/app_options/domain/reopsitories/app_options_repository_interface.dart';
import 'package:rafeek_app/core/localization/localization_controller.dart';
import 'package:rafeek_app/features/auth/controllers/auth_controller.dart';
import 'package:rafeek_app/features/auth/domain/repositories/auth_repositories.dart';
import 'package:rafeek_app/features/auth/domain/repositories/auth_repositories_interface.dart';
import 'package:rafeek_app/core/food/domain/repositories/food_repository.dart';
import 'package:rafeek_app/core/food/domain/repositories/food_repository_interface.dart';
import 'package:rafeek_app/features/auth/services/google_sign_in_service.dart';
import 'package:rafeek_app/features/notification/services/notification_service.dart';
import 'package:rafeek_app/util/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> init() async {
  final sharedPreferences = await SharedPreferences.getInstance();

  Get.put<SharedPreferences>(sharedPreferences, permanent: true);

  Get.put<LocalizationController>(
    LocalizationController(prefs: sharedPreferences),
    permanent: true,
  );

  Get.lazyPut(() => GoogleSignInService(), fenix: true);

  await Get.putAsync<NotificationService>(
    () => NotificationService().init(),
    permanent: true,
  );

  Get.put<ApiClient>(
    ApiClient(
      appBaseUrl: AppConstants.baseUrl,
      sharedPreferences: sharedPreferences,
    ),
    permanent: true,
  );

  Get.put<AuthRepositoriesInterface>(
    AuthRepositories(
      apiClient: Get.find<ApiClient>(),
      googleSignInService: Get.find<GoogleSignInService>(),
    ),
    permanent: true,
  );

  Get.put<AuthController>(
    AuthController(authRepository: Get.find<AuthRepositoriesInterface>()),
    permanent: true,
  );

  Get.put<AppOptionsRepositoryInterface>(
    AppOptionsRepository(apiClient: Get.find<ApiClient>()),
    permanent: true,
  );

  Get.put<AppOptionsController>(
    AppOptionsController(
      appOptionsRepository: Get.find<AppOptionsRepositoryInterface>(),
    ),
    permanent: true,
  );

  Get.lazyPut<FoodRepositoryInterface>(
    () => FoodRepository(apiClient: Get.find<ApiClient>()),
    fenix: true,
  );
}
