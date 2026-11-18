import 'package:get/get.dart';
import 'package:rafeek_app/core/screens/no_Internet_screen.dart';
import 'package:rafeek_app/features/auth/screens/auth_check_screen.dart';
import 'package:rafeek_app/features/injection/bindings/injection_binding.dart';
import 'package:rafeek_app/features/lets_talk/bindings/lets_talk_binding.dart';
import 'package:rafeek_app/features/lets_talk/screens/lets_talk_screen.dart';
import 'package:rafeek_app/features/log/bindings/log_binding.dart';
import 'package:rafeek_app/features/log/screens/add_meal_screen.dart';
import 'package:rafeek_app/features/log/screens/custom_camera_screen.dart';
import 'package:rafeek_app/features/notification/bindings/notification_binding.dart';
import 'package:rafeek_app/features/profile/bindings/profile_binding.dart';
import 'package:rafeek_app/features/profile/screens/edit_profile_screen.dart';
import 'package:rafeek_app/features/auth/screens/forgot_password_screen.dart';
import 'package:rafeek_app/features/auth/screens/login_screen.dart';
import 'package:rafeek_app/features/auth/screens/verify_otp_screen.dart';
import 'package:rafeek_app/features/auth/screens/register_screen.dart';
import 'package:rafeek_app/features/auth/screens/reset_password_screen.dart';
import 'package:rafeek_app/features/dashboard/bindings/dashboard_binding.dart';
import 'package:rafeek_app/features/navigation/bindings/navigation_binding.dart';
import 'package:rafeek_app/features/navigation/screens/main_navigation_screen.dart';
import 'package:rafeek_app/features/notification/screens/notifications_screen.dart';
import 'package:rafeek_app/features/onboarding/bindings/onboarding_binding.dart';
import 'package:rafeek_app/features/onboarding/screens/onboarding_screen.dart';
import 'package:rafeek_app/features/profile_setup/bindings/profile_setup_binding.dart';
import 'package:rafeek_app/features/profile_setup/screens/calories_screen.dart';
import 'package:rafeek_app/features/profile_setup/screens/profile_setup_screen.dart';
import 'package:rafeek_app/features/injection/screens/injection_screen.dart';
import 'package:rafeek_app/features/progress/bindings/progress_binding.dart';

class RouteHelper {
  static const String initial = '/';
  static const String signIn = '/sign-in';
  static const String authCheck = '/auth-check';
  static const String onboarding = '/onboarding';
  static const String login = '/log-in';
  static const String register = '/register';
  static const String profileSetup = '/profile-setup';
  static const String forgotPassword = '/forgot-password';
  static const String verifyOtp = '/verify_otp';
  static const String resetPassword = '/reset-password';
  static const String calories = '/calories';
  static const String notifications = '/notifications';
  static const String system = '/system';
  static const String editProfile = '/edit-profile';
  static const String addMeal = '/add-meal';
  static const String noInternet = '/no-internet';
  static const String letsTalk = '/lets-talk';
  static const String customCamera = '/custom-camera';
  static List<GetPage> routes = [
    GetPage(
      name: onboarding,
      page: () => const OnboardingScreen(),
      binding: OnboardingBinding(),
    ),
    GetPage(
      name: authCheck,
      page: () => const AuthCheckScreen(),
      binding: OnboardingBinding(),
    ),
    GetPage(name: login, page: () => const LoginScreen()),
    GetPage(name: register, page: () => const RegisterScreen()),
    GetPage(
      name: profileSetup,
      page: () => const ProfileSetupScreen(),
      binding: ProfileSetupBinding(),
    ),
    GetPage(name: forgotPassword, page: () => const ForgotPasswordScreen()),
    GetPage(name: verifyOtp, page: () => const VerifyOtpScreen()),
    GetPage(name: resetPassword, page: () => const ResetPasswordScreen()),
    GetPage(
      name: initial,
      page: () => const MainNavigationScreen(),
      bindings: [
        NavigationBinding(),
        DashboardBinding(),
        LogBinding(),
        ProfileBinding(),
        InjectionBinding(),
        ProgressBinding(),
      ],
    ),
    GetPage(name: calories, page: () => const CaloriesScreen()),
    GetPage(
      name: notifications,
      page: () => const NotificationsScreen(),
      binding: NotificationBinding(),
    ),
    GetPage(
      name: system,
      page: () => const InjectionScreen(),
      // binding: InjectionBinding(),
    ),
    GetPage(
      name: editProfile,
      page: () => const EditProfileScreen(),
      binding: ProfileBinding(),
    ),
    GetPage(name: addMeal, page: () => const AddMealScreen()),
    GetPage(name: noInternet, page: () => const NoInternetScreen()),
    GetPage(
      name: letsTalk,
      page: () => const LetsTalkScreen(),
      binding: LetsTalkBinding(),
    ),
    GetPage(name: customCamera, page: () => const CustomCameraScreen()),
  ];
}
