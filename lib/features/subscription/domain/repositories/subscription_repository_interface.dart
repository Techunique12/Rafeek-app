import 'package:get/get.dart';

abstract class SubscriptionRepositoryInterface {
  Future<Response> getSubscriptionPlans();
  Future<Response> startSubscription(String plan);
  Future<Response> cancelFreeTrial();
}
