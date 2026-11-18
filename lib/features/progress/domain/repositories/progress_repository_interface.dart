import 'package:get/get.dart';

abstract class ProgressRepositoryInterface {
  Future<Response> getProgressStatistics({String range = 'week'});
  Future<Response> logTodayWeight(double weight);
}
