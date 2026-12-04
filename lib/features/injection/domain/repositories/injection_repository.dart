import 'package:get/get.dart';
import 'package:rafeek_app/api/api_client.dart';
import 'package:rafeek_app/features/injection/domain/repositories/injection_repository_interface.dart';
import 'package:rafeek_app/util/app_constants.dart';

class InjectionRepository implements InjectionRepositoryInterface {
  final ApiClient apiClient;
  InjectionRepository({required this.apiClient});

  @override
  Future<Response> getInjectionHistory({int page = 1}) async {
    return await apiClient.getData('${AppConstants.injections}?page=$page');
  }

  @override
  Future<Response> saveDose(double dose) {
    return apiClient.postData(AppConstants.injections, {"dose": dose});
  }

  @override
  Future<Response<dynamic>> getInjectionsSettings() {
    return apiClient.getData(AppConstants.injectionsSettings);
  }

  @override
  Future<Response<dynamic>> updateInjectionsSettings(
    bool isEnabled,
    String injectionName,
  ) {
    return apiClient.putData(AppConstants.injectionsSettings, {
      "enabled": isEnabled,
      "injection_name": injectionName,
    });
  }
}
