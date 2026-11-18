import 'package:get/get_connect/http/src/response/response.dart';
import 'package:rafeek_app/api/api_client.dart';
import 'package:rafeek_app/features/progress/domain/repositories/progress_repository_interface.dart';
import 'package:rafeek_app/util/app_constants.dart';

class ProgressRepository implements ProgressRepositoryInterface {
  final ApiClient apiClient;
  ProgressRepository({required this.apiClient});

  @override
  Future<Response> getProgressStatistics({String range = 'week'}) {
    return apiClient.getData('${AppConstants.progressUri}?range=$range');
  }

  @override
  Future<Response> logTodayWeight(double weight) {
    return apiClient.postData(AppConstants.logWeightUri, {'weight': weight});
  }
}
