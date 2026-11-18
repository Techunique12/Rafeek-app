import 'package:get/get_connect/http/src/response/response.dart';
import 'package:rafeek_app/api/api_client.dart';
import 'package:rafeek_app/features/profile_setup/domain/models/profile_setup_model.dart';
import 'package:rafeek_app/features/profile_setup/domain/repositories/profile_setup_repository_interface.dart';
import 'package:rafeek_app/util/app_constants.dart';

class ProfileSetupRepository implements ProfileSetupRepositoryInterface {
  final ApiClient apiClient;

  ProfileSetupRepository({required this.apiClient});

  @override
  Future<Response<dynamic>> saveProfileOnboarding(ProfileSetupModel model) {
    return apiClient.putData(AppConstants.saveOnboarding, model.toJson());
  }
}
