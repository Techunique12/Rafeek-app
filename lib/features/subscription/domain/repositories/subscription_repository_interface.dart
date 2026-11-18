import 'package:get/get.dart';

abstract class SubscriptionRepositoryInterface {
  Future<Response> getSubscriptionPlans();
  Future<Response> startFreeTrial(String plan);
  Future<Response> cancelFreeTrial();
}
