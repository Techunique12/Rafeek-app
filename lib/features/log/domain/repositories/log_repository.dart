import 'dart:io';

import 'package:get/get_connect/http/src/response/response.dart';
import 'package:rafeek_app/api/api_client.dart';
import 'package:rafeek_app/features/log/domain/models/custom_meal_request_model.dart';
import 'package:rafeek_app/features/log/domain/models/meal_log_model.dart';
import 'package:rafeek_app/features/log/domain/repositories/log_repository_interface.dart';
import 'package:rafeek_app/util/app_constants.dart';

class LogRepository implements LogRepositoryInterface {
  final ApiClient apiClient;
  LogRepository({required this.apiClient});

  @override
  Future<Response> getTodayLog() {
    return apiClient.getData(AppConstants.meals);
  }

  @override
  Future<Response<dynamic>> addFoodsInGrams(
    List<AddMealItemModel> items,
    String mealType,
  ) {
    return apiClient.postData(AppConstants.meals, {
      'items': items.map((item) => item.toJson()).toList(),
      'meal_type': mealType,
    });
  }

  @override
  Future<Response> addCustomMeal(CustomMealRequestModel meal) {
    return apiClient.postData(AppConstants.customMealUri, meal.toJson());
  }

  @override
  Future<Response> scanMeal(File mealImage) {
    return apiClient.postMultipartData(
      AppConstants.scanMealUri,
      file: mealImage,
    );
  }
}
