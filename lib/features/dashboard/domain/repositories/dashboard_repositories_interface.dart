import 'package:get/get.dart';

abstract class DashboardRepositoriesInterface {
  Future<Response> getHomeSummary();
  Future<Response> updateWaterIntake(int cups);
}
