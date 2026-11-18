import 'package:get/get.dart';

abstract class SosRepositoryInterface {
  Future<Response> getFeelings();
  Future<Response> getFeelingSuggestions(String feeling);

  Future<Response> feelBetter(int id);
}
