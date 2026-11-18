import 'package:rafeek_app/core/enums/gender_enum.dart';

class ProfileSetupModel {
  Gender gender;
  int age;
  double weight;
  int height;
  String goal;
  String activityLevel;
  bool usesWeightLossInjections;

  ProfileSetupModel({
    required this.activityLevel,
    required this.age,
    required this.gender,
    required this.goal,
    required this.height,
    required this.usesWeightLossInjections,
    required this.weight,
  });

  Map<String, dynamic> toJson() {
    return {
      'gender': gender.name,
      'age': age,
      'weight': weight,
      'height': height,
      'goal': goal,
      'activity_level': activityLevel,
      'uses_weight_loss_injections': usesWeightLossInjections,
    };
  }
}
