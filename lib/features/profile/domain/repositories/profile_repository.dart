import 'package:get/get.dart';
import 'package:rafeek_app/api/api_client.dart';
import 'package:rafeek_app/features/auth/domain/models/user_model.dart';
import 'package:rafeek_app/features/profile/domain/repositories/profile_repository_interface.dart';
import 'package:rafeek_app/util/app_constants.dart';

class ProfileRepository implements ProfileRepositoryInterface {
  final ApiClient apiClient;
  ProfileRepository({required this.apiClient});

  @override
  Future<Response> updateProfile(UserModel user) {
    return apiClient.putData(AppConstants.profile, user.toJson());
  }

  @override
  Future<Response> updateGoal(String goal) {
    return apiClient.putData(AppConstants.profile, {"goal": goal});
  }

  @override
  Future<Response> updateDailyCalorie(double calorie) {
    return apiClient.putData(AppConstants.profile, {
      "daily_calorie_goal": calorie,
    });
  }
}
