import 'package:get/get.dart';
import 'package:rafeek_app/api/api_client.dart';
import 'package:rafeek_app/features/dashboard/controllers/dashboard_controller.dart';
import 'package:rafeek_app/features/dashboard/domain/repositories/dashboard_repositories.dart';
import 'package:rafeek_app/features/dashboard/domain/repositories/dashboard_repositories_interface.dart';

class DashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DashboardRepositoriesInterface>(
      () => DashboardRepositories(apiClient: Get.find<ApiClient>()),
    );
    Get.lazyPut<DashboardController>(
      () => DashboardController(
        dashboardRepository: Get.find<DashboardRepositoriesInterface>(),
      ),
    );
  }
}
