import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/core/enums/social_login_type.dart';

import 'package:rafeek_app/core/widgets/custom_snackbar_widget.dart';
import 'package:rafeek_app/features/auth/domain/models/register_model.dart';
import 'package:rafeek_app/features/auth/domain/models/user_model.dart';
import 'package:rafeek_app/features/auth/domain/repositories/auth_repositories_interface.dart';
import 'package:rafeek_app/features/notification/services/notification_service.dart';
import 'package:rafeek_app/helper/handel_error_helper.dart';
import 'package:rafeek_app/helper/route_helper.dart';

class AuthController extends GetxController {
  final AuthRepositoriesInterface authRepository;

  AuthController({required this.authRepository});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isRememberMe = false;
  bool get isRememberMe => _isRememberMe;

  bool _hasConnectionError = false;
  bool get hasConnectionError => _hasConnectionError;

  bool _isDeletingAccount = false;
  bool get isDeletingAccount => _isDeletingAccount;

  UserModel? _user;
  UserModel? get user => _user;

  bool get isPremium => _user?.isPremium ?? false;

  static const int otpResendCooldown = 60;

  Timer? _otpResendTimer;

  int _remainingOtpSeconds = 0;
  int get remainingOtpSeconds => _remainingOtpSeconds;

  bool _isResendingOtp = false;
  bool get isResendingOtp => _isResendingOtp;

  bool get canResendOtp => _remainingOtpSeconds == 0 && !_isResendingOtp;

  String get formattedOtpTime {
    final minutes = (_remainingOtpSeconds ~/ 60).toString().padLeft(2, '0');

    final seconds = (_remainingOtpSeconds % 60).toString().padLeft(2, '0');

    return '$minutes:$seconds';
  }

  void startOtpResendCooldown() {
    _otpResendTimer?.cancel();

    _remainingOtpSeconds = otpResendCooldown;
    update();

    _otpResendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingOtpSeconds <= 1) {
        timer.cancel();
        _otpResendTimer = null;
        _remainingOtpSeconds = 0;
      } else {
        _remainingOtpSeconds--;
      }

      update();
    });
  }

  void _stopOtpResendCooldown() {
    _otpResendTimer?.cancel();
    _otpResendTimer = null;
    _remainingOtpSeconds = 0;
  }

  Future<Map<String, String>?> register(RegisterModel model) async {
    if (_isLoading) return null;

    _isLoading = true;
    update();

    try {
      final Response response = await authRepository.register(model);

      final int statusCode = response.statusCode ?? 0;
      final body = response.body;

      if (statusCode >= 200 && statusCode < 300) {
        final token = body['token'];

        if (token == null || token.toString().isEmpty) {
          debugPrint('Registration succeeded but token is missing');
        }

        _user = UserModel.fromJson(body['user']);

        await authRepository.saveToken(token.toString());

        await _registerPushDevice();

        Get.offAllNamed(RouteHelper.profileSetup);
        return null;
      }

      if (statusCode == 422) {
        final errors = body['errors'] as Map<String, dynamic>? ?? {};

        return {
          for (final key in ['email', 'phone_number'])
            if (errors[key] is List && (errors[key] as List).isNotEmpty)
              key: errors[key].first.toString(),
        };
      }

      return null;
    } catch (e, stackTrace) {
      debugPrint('Error register: $e');
      debugPrint('$stackTrace');
      return null;
    } finally {
      _isLoading = false;
      update();
    }
  }

  Future<void> login({
    required String email,
    required String password,
    bool? isRememberMe,
  }) async {
    if (_isLoading) return;

    _isLoading = true;
    update();

    try {
      final Response response = await authRepository.login(email, password);

      final int statusCode = response.statusCode ?? 0;

      if (statusCode >= 200 && statusCode < 300) {
        final body = response.body;
        final token = body['token'];

        if (token == null || token.toString().isEmpty) {
          throw Exception('Login succeeded but token is missing');
        }

        _user = UserModel.fromJson(body['user']);

        await authRepository.saveToken(token.toString());

        await _registerPushDevice();

        // Remember Me handling
        if (isRememberMe == true) {
          _isRememberMe = true;
          await authRepository.saveCredentials(email, password);
        } else if (isRememberMe == false) {
          _isRememberMe = false;
          await authRepository.clearCredentials();
        }

        if (_user?.isNewUser == true) {
          Get.offAllNamed(RouteHelper.profileSetup);
        } else {
          Get.offAllNamed(RouteHelper.initial);
        }
      }
    } catch (e, stackTrace) {
      debugPrint('Error login: $e');
      debugPrint('$stackTrace');
    } finally {
      _isLoading = false;
      update();
    }
  }

  Future<bool> getMe() async {
    _hasConnectionError = false;

    final token = authRepository.getToken();

    if (token == null || token.isEmpty) {
      _user = null;
      update();
      return false;
    }

    try {
      final Response response = await authRepository.getMe();

      final int statusCode = response.statusCode ?? 0;

      if (statusCode >= 200 && statusCode < 300) {
        _user = UserModel.fromJson(response.body['data']);
        update();
        return true;
      }

      if (statusCode == 0 || statusCode == -1 || statusCode == -2) {
        _hasConnectionError = true;
        return false;
      }

      if (statusCode == 401) {
        await authRepository.clearToken();
        _user = null;
        update();
        return false;
      }

      return false;
    } catch (e) {
      debugPrint('Error getMe: $e');
      _hasConnectionError = true;
      return false;
    }
  }

  Future<void> logout() async {
    if (_isLoading) return;

    _isLoading = true;
    update();

    try {
      final Response response = await authRepository.logout();

      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.find<NotificationService>().onLogout();

        await authRepository.clearToken();

        _user = null;

        Get.offAllNamed(RouteHelper.login);
      }
    } catch (e) {
      debugPrint('Error logout: $e');
    } finally {
      _isLoading = false;
      update();
    }
  }

  void toggleRememberMe() {
    _isRememberMe = !_isRememberMe;
    update();
  }

  String get rememberedEmail {
    return authRepository.getRememberedEmail();
  }

  String get rememberedPassword {
    return authRepository.getRememberedPassword();
  }

  Future<void> forgotPassword({required String phoneNumber}) async {
    if (_isLoading) return;

    _isLoading = true;
    update();

    try {
      final Response response = await authRepository.forgotPassword(
        phoneNumber,
      );

      final int statusCode = response.statusCode ?? 0;

      if (statusCode >= 200 && statusCode < 300) {
        startOtpResendCooldown();

        Get.toNamed(RouteHelper.verifyOtp, arguments: phoneNumber);
      }
    } catch (e) {
      debugPrint('Error sending OTP: $e');
    } finally {
      _isLoading = false;
      update();
    }
  }

  Future<bool> resendOtp({required String phoneNumber}) async {
    if (!canResendOtp) return false;

    _isResendingOtp = true;
    update();

    try {
      final Response response = await authRepository.forgotPassword(
        phoneNumber,
      );

      final int statusCode = response.statusCode ?? 0;

      if (statusCode >= 200 && statusCode < 300) {
        startOtpResendCooldown();
        return true;
      }

      debugPrint('Resend OTP failed: $statusCode');
      return false;
    } catch (e) {
      debugPrint('Error resending OTP: $e');
      return false;
    } finally {
      _isResendingOtp = false;
      update();
    }
  }

  Future<bool> verifyOtp({
    required String phoneNumber,
    required String otp,
  }) async {
    if (_isLoading) return false;

    _isLoading = true;
    update();

    try {
      final response = await authRepository.verifyOtp(phoneNumber, otp);

      final int statusCode = response.statusCode ?? 0;

      if (statusCode < 200 || statusCode >= 300) {
        return false;
      }

      final resetToken = response.body['reset_token'];

      if (resetToken == null || resetToken.toString().isEmpty) {
        debugPrint('Reset token is missing');
        return false;
      }

      Get.offNamed(
        RouteHelper.resetPassword,
        arguments: {'token': resetToken.toString(), 'phone': phoneNumber},
      );

      return true;
    } catch (e) {
      debugPrint('Error verify otp: $e');
      return false;
    } finally {
      _isLoading = false;
      update();
    }
  }

  Future<void> resetPassword({
    required String phoneNumber,
    required String resetToken,
    required String password,
  }) async {
    if (_isLoading) return;

    _isLoading = true;
    update();

    try {
      final Response response = await authRepository.resetPassword(
        phoneNumber,
        resetToken,
        password,
      );

      final int statusCode = response.statusCode ?? 0;

      if (statusCode >= 200 && statusCode < 300) {
        Get.offAllNamed(RouteHelper.login);
        return;
      }

      final body = response.body;
      final message = body['message']?.toString() ?? '';

      final errorMessage = HandelErrorHelper.getResetPasswordErrorMessage(
        message,
      );

      showCustomSnackBar(errorMessage);
    } catch (e) {
      debugPrint('Error reset password: $e');
    } finally {
      _isLoading = false;
      update();
    }
  }

  void updateUser(UserModel newUser) {
    _user = newUser;
    update();
  }

  Future<void> deleteAccount({required String password}) async {
    if (_isDeletingAccount) return;

    _isDeletingAccount = true;
    update();

    try {
      final Response response = await authRepository.deleteAccount(password);

      final int statusCode = response.statusCode ?? 0;

      if (statusCode >= 200 && statusCode < 300) {
        // Unregister push notifications.
        if (Get.isRegistered<NotificationService>()) {
          Get.find<NotificationService>().onLogout();
        }

        // Clear local authentication data.
        await authRepository.clearToken();
        await authRepository.clearCredentials();

        _user = null;
        _isRememberMe = false;
        _hasConnectionError = false;

        showCustomSnackBar('account_deleted_successfully'.tr, isError: false);

        Get.offAllNamed(RouteHelper.login);
        return;
      }

      if (statusCode == 422) {
        showCustomSnackBar('incorrect_password'.tr);
        return;
      }

      if (statusCode == 401) {
        showCustomSnackBar('session_expired'.tr);
        return;
      }

      debugPrint('Delete account error: $statusCode - ${response.body}');

      showCustomSnackBar('something_went_wrong'.tr);
    } catch (e, stackTrace) {
      debugPrint('Error deleting account: $e');
      debugPrintStack(stackTrace: stackTrace);

      showCustomSnackBar('something_went_wrong'.tr);
    } finally {
      _isDeletingAccount = false;
      update();
    }
  }

  Future<void> _registerPushDevice() async {
    try {
      final notificationService = Get.find<NotificationService>();

      await notificationService.registerDeviceAfterLogin(
        registerDevice: (token) async {
          final response = await authRepository.registerDevice(token);

          final statusCode = response.statusCode ?? 0;

          if (statusCode >= 200 && statusCode < 300) {
            debugPrint('Push device registered successfully');
            return true;
          }

          debugPrint(
            'Push device registration failed: '
            '$statusCode - ${response.body}',
          );

          return false;
        },
      );
    } catch (e, stackTrace) {
      debugPrint('Register push device error: $e');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> signInWithSocial({required SocialLoginType provider}) async {
    if (_isLoading) return;

    _isLoading = true;
    update();

    try {
      final response = await authRepository.signInWithSocial(provider.name);

      final statusCode = response.statusCode ?? 0;

      if (statusCode >= 200 && statusCode < 300) {
        final body = response.body;
        final token = body['token'];

        if (token == null || token.toString().isEmpty) {
          throw Exception('Social login succeeded but token is missing');
        }

        _user = UserModel.fromJson(body['user']);

        // Save new token
        await authRepository.saveToken(token.toString());

        // Clear old Remember Me credentials
        await authRepository.clearCredentials();
        _isRememberMe = false;

        // Register push device
        await _registerPushDevice();

        // Navigate
        if (_user?.isNewUser == true) {
          Get.offAllNamed(RouteHelper.profileSetup);
        } else {
          Get.offAllNamed(RouteHelper.initial);
        }
      }
    } catch (e, stackTrace) {
      debugPrint('Error signing in with ${provider.name}: $e');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      _isLoading = false;
      update();
    }
  }

  @override
  void onClose() {
    _stopOtpResendCooldown();
    super.onClose();
  }
}
