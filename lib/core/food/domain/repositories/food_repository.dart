import 'package:get/get.dart';
import 'package:rafeek_app/api/api_client.dart';
import 'package:rafeek_app/core/food/domain/repositories/food_repository_interface.dart';
import 'package:rafeek_app/util/app_constants.dart';

class FoodRepository implements FoodRepositoryInterface {
  final ApiClient apiClient;

  FoodRepository({required this.apiClient});

  @override
  Future<Response> searchFoods({required String search, int page = 1}) async {
    return await apiClient.getData(
      '${AppConstants.foods}?search=$search&page=$page',
    );
  }
}
