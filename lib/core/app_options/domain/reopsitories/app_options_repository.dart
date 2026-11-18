import 'package:get/get_connect/http/src/response/response.dart';
import 'package:rafeek_app/api/api_client.dart';
import 'package:rafeek_app/core/app_options/domain/reopsitories/app_options_repository_interface.dart';
import 'package:rafeek_app/util/app_constants.dart';

class AppOptionsRepository implements AppOptionsRepositoryInterface {
  final ApiClient apiClient;
  AppOptionsRepository({required this.apiClient});

  @override
  Future<Response> getOptionsTypes() {
    return apiClient.getData(AppConstants.options, handleError: false);
  }
}
