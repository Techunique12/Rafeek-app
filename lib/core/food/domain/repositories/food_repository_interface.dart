import 'package:get/get.dart';

abstract class FoodRepositoryInterface {
  Future<Response> searchFoods({required String search, int page = 1});
}
