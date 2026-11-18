import 'package:get/get.dart';
import 'package:rafeek_app/features/profile_setup/domain/models/profile_setup_model.dart';

abstract class ProfileSetupRepositoryInterface {
  Future<Response> saveProfileOnboarding(ProfileSetupModel model);
}
