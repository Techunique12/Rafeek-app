import 'dart:io';

import 'package:get/get.dart';
import 'package:rafeek_app/features/log/domain/models/custom_meal_request_model.dart';
import 'package:rafeek_app/features/log/domain/models/meal_log_model.dart';

abstract class LogRepositoryInterface {
  Future<Response> getTodayLog();
  Future<Response> addFoodsInGrams(
    List<AddMealItemModel> meals,
    String mealType,
  );
  Future<Response> addCustomMeal(CustomMealRequestModel meal);
  Future<Response> scanMeal(File mealImage);
}
