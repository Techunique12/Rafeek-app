import 'package:get/get.dart';
import 'package:rafeek_app/api/api_client.dart';
import 'package:rafeek_app/features/lets_talk/domain/repositories/lets_talk_repository_interface.dart';
import 'package:rafeek_app/util/app_constants.dart';

class LetsTalkRepository implements LetsTalkRepositoryInterface {
  final ApiClient apiClient;

  LetsTalkRepository({required this.apiClient});

  @override
  Future<Response> searchFoods({required String search, int page = 1}) async {
    return await apiClient.getData(
      '${AppConstants.foods}?search=$search&page=$page',
    );
  }

  @override
  Future<Response> analyzeDecision({required Map<String, dynamic> body}) async {
    return await apiClient.postData(AppConstants.analyzeDecision, body);
  }

  @override
  Future<Response> saveMeal({required Map<String, dynamic> body}) async {
    return await apiClient.postData(AppConstants.meals, body);
  }
}
