import 'package:rafeek_app/core/enums/gender_enum.dart';

class UserModel {
  final int id;
  final String name;
  final String email;
  final String phoneNumber;
  final String country;
  final String systemType;

  final int? age;
  final Gender? gender;
  final double? weight;
  final String? weightUnit;
  final double? weightInUnit;
  final double? height;
  final String? goal;
  final String? activityLevel;

  final bool usesWeightLossInjections;

  final double? dailyCalories;
  final double? recommendedDailyCalories;
  final double? dailyCalorieGoal;

  final bool isPremium;

  final String? trialEndsAt;
  final String? emailVerifiedAt;
  final String? createdAt;
  final bool hasPassword;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phoneNumber,
    required this.country,
    required this.systemType,
    this.age,
    this.gender,
    this.weight,
    this.weightUnit,
    this.weightInUnit,
    this.height,
    this.goal,
    this.activityLevel,
    required this.usesWeightLossInjections,
    this.dailyCalories,
    this.recommendedDailyCalories,
    this.dailyCalorieGoal,
    required this.isPremium,
    this.trialEndsAt,
    this.emailVerifiedAt,
    this.createdAt,
    required this.hasPassword,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phoneNumber: json['phone_number'] ?? '',
      country: json['country'] ?? '',
      systemType: json['system_type'] ?? '',

      age: json['age'],

      gender: _parseGender(json['gender']),

      weight: _toDouble(json['weight']),
      weightUnit: json['weight_unit'],
      weightInUnit: _toDouble(json['weight_in_unit']),
      height: _toDouble(json['height']),

      goal: json['goal'],
      activityLevel: json['activity_level'],

      usesWeightLossInjections: json['uses_weight_loss_injections'] ?? false,

      dailyCalories: _toDouble(json['daily_calories']),
      recommendedDailyCalories: _toDouble(json['recommended_daily_calories']),
      dailyCalorieGoal: _toDouble(json['daily_calorie_goal']),

      isPremium: json['is_premium'] ?? false,

      trialEndsAt: json['trial_ends_at'],
      emailVerifiedAt: json['email_verified_at'],
      createdAt: json['created_at'],
      hasPassword: json['has_password'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone_number': phoneNumber,
      'country': country,
      'system_type': systemType,
      'age': age,
      'gender': gender?.name,
      'weight': weight,
      'weight_unit': weightUnit,
      'weight_in_unit': weightInUnit,
      'height': height,
      'goal': goal,
      'activity_level': activityLevel,
      'uses_weight_loss_injections': usesWeightLossInjections,
      'daily_calories': dailyCalories,
      'recommended_daily_calories': recommendedDailyCalories,
      'daily_calorie_goal': dailyCalorieGoal,
      'is_premium': isPremium,
      'trial_ends_at': trialEndsAt,
      'email_verified_at': emailVerifiedAt,
      'created_at': createdAt,
    };
  }

  UserModel copyWith({
    int? id,
    String? name,
    String? email,
    String? phoneNumber,
    String? country,
    String? systemType,
    int? age,
    Gender? gender,
    double? weight,
    String? weightUnit,
    double? weightInUnit,
    double? height,
    String? goal,
    String? activityLevel,
    bool? usesWeightLossInjections,
    double? dailyCalories,
    double? recommendedDailyCalories,
    double? dailyCalorieGoal,
    bool? isPremium,
    String? trialEndsAt,
    String? emailVerifiedAt,
    String? createdAt,
    bool? hasPassword,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      country: country ?? this.country,
      systemType: systemType ?? this.systemType,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      weight: weight ?? this.weight,
      weightUnit: weightUnit ?? this.weightUnit,
      weightInUnit: weightInUnit ?? this.weightInUnit,
      height: height ?? this.height,
      goal: goal ?? this.goal,
      activityLevel: activityLevel ?? this.activityLevel,
      usesWeightLossInjections:
          usesWeightLossInjections ?? this.usesWeightLossInjections,
      dailyCalories: dailyCalories ?? this.dailyCalories,
      recommendedDailyCalories:
          recommendedDailyCalories ?? this.recommendedDailyCalories,
      dailyCalorieGoal: dailyCalorieGoal ?? this.dailyCalorieGoal,
      isPremium: isPremium ?? this.isPremium,
      trialEndsAt: trialEndsAt ?? this.trialEndsAt,
      emailVerifiedAt: emailVerifiedAt ?? this.emailVerifiedAt,
      createdAt: createdAt ?? this.createdAt,
      hasPassword: hasPassword ?? this.hasPassword,
    );
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value.toString());
  }

  static Gender? _parseGender(dynamic value) {
    if (value == null) return null;

    switch (value.toString().toLowerCase()) {
      case 'male':
        return Gender.male;
      case 'female':
        return Gender.female;
      default:
        return null;
    }
  }

  bool get isProfileCompleted =>
      age != null &&
      gender != null &&
      weight != null &&
      height != null &&
      goal != null;

  bool get isNewUser => !isProfileCompleted;
}
