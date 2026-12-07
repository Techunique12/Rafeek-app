import 'package:flutter/material.dart';
import 'package:rafeek_app/core/localization/model/language_model.dart';
import 'package:rafeek_app/util/images.dart';

class AppConstants {
  static const String appName = "app_name";
  static const String appVersion = "1.0.0";

  static const String baseUrl = 'https://rafiq.tech-unique.com';

  static const String fontFamily = 'Omnes';

  // Auth
  static const String _auth = '/api/auth';

  static const String login = '$_auth/login';
  static const String register = '$_auth/register';
  static const String me = '$_auth/me';
  static const String logout = '$_auth/logout';
  static const String logoutAll = '$_auth/logout-all';
  static const String devices = '/api/devices';
  static const String social = '$_auth/social';

  // Options
  static const String options = '/api/options';

  // Profile / Onboarding
  static const String profile = '/api/profile';
  static const String saveOnboarding = '$profile/onboarding';
  static const String deleteAccount = '/api/account';

  // Forgot Password
  static const String forgotPassword = '$_auth/forgot-password';
  static const String verifyOtp = '$_auth/verify-otp';
  static const String resetPassword = '$_auth/reset-password';

  // Home
  static const String home = '/api/home';
  static const String water = '/api/water';
  static const String injections = '/api/injections';
  static const String injectionsSettings = '/api/injection-settings';

  static const String notifications = '/api/notifications';
  static String notificationRead(String id) => '$notifications/$id/read';
  static const String notificationsReadAll = '$notifications/read-all';
  static const String sos = '/api/sos';
  static String sosFeelBetter(int id) => '$sos/$id/feel-better';
  static const String subscription = '/api/subscription';
  static const String subscriptionTrial = '$subscription/trial';

  // Let's Talk
  static const String foods = '/api/foods';
  static const String decisions = '/api/decisions';
  static const String analyzeDecision = '$decisions/analyze';

  // Meal Log
  static const String meals = '/api/meals';
  static const String customMealUri = '$meals/custom';
  static const String scanMealUri = '$meals/scan';
  static String deleteMealUri(int id) => '$meals/$id';

  // Progress
  static const String progressUri = '/api/progress';
  static const String logWeightUri = '/api/weights';

  // Shared Preferences Keys
  static const String onboardingCompleted = 'onboarding_completed';
  static const String token = 'waiter_token';
  static const String resetToken = 'reset_token';
  static const String languageKey = 'waiter_language_code';
  static const String deviceName = 'rafeek_app';
  static const String rememberedEmail = 'remembered_email';
  static const String userIdKey = 'user_id';
  static const String rememberedPassword = 'remembered_password';

  // Goals
  static const String goalBuildMuscle = 'build_muscle';
  static const String goalLoseWeight = 'lose_weight';
  static const String goalMaintainWeight = 'maintain_weight';
  static const String goalImproveHealth = 'improve_health';

  // Languages
  static List<LanguageModel> languages = [
    LanguageModel(
      imageUrl: Images.english,
      languageName: 'English',
      language: const Locale('en', 'US'),
    ),
    LanguageModel(
      imageUrl: Images.arabic,
      languageName: 'العربية',
      language: const Locale('ar', 'SA'),
    ),
  ];
}
