import 'package:get/get.dart';
import 'package:rafeek_app/features/auth/domain/models/user_model.dart';

abstract class ProfileRepositoryInterface {
  Future<Response> updateProfile(UserModel user);
  Future<Response> updateGoal(String goal);
  Future<Response> updateDailyCalorie(double calorie);
}
