import 'package:get/get_connect/http/src/response/response.dart';
import 'package:rafeek_app/api/api_client.dart';
import 'package:rafeek_app/features/dashboard/domain/repositories/dashboard_repositories_interface.dart';
import 'package:rafeek_app/util/app_constants.dart';

class DashboardRepositories implements DashboardRepositoriesInterface {
  final ApiClient apiClient;
  DashboardRepositories({required this.apiClient});

  @override
  Future<Response> getHomeSummary() {
    return apiClient.getData(AppConstants.home);
  }

  @override
  Future<Response> updateWaterIntake(int cups) {
    return apiClient.putData(AppConstants.water, {"cups": cups});
  }
}
