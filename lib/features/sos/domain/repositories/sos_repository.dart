import 'package:get/get_connect/http/src/response/response.dart';
import 'package:rafeek_app/api/api_client.dart';
import 'package:rafeek_app/features/sos/domain/repositories/sos_repository_interface.dart';
import 'package:rafeek_app/util/app_constants.dart';

class SosRepository implements SosRepositoryInterface {
  final ApiClient apiClient;
  SosRepository({required this.apiClient});

  @override
  Future<Response> getFeelings() {
    return apiClient.getData(AppConstants.sos);
  }

  @override
  Future<Response> getFeelingSuggestions(String feeling) {
    return apiClient.postData(AppConstants.sos, {"feeling": feeling});
  }

  @override
  Future<Response<dynamic>> feelBetter(int id) {
    return apiClient.postData(AppConstants.sosFeelBetter(id), {});
  }
}
