import 'package:get/get.dart';

abstract class InjectionRepositoryInterface {
  Future<Response> getInjectionHistory({int page = 1});
  Future<Response> saveDose(double dose);
  Future<Response> getInjectionsSettings();
  Future<Response> updateInjectionsSettings(
    bool isEnabled,
    String injectionName,
  );
}
