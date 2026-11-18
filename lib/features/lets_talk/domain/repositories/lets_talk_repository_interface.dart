import 'package:get/get.dart';

abstract class LetsTalkRepositoryInterface {
  Future<Response> searchFoods({required String search, int page = 1});

  Future<Response> analyzeDecision({required Map<String, dynamic> body});

  Future<Response> saveMeal({required Map<String, dynamic> body});
}
