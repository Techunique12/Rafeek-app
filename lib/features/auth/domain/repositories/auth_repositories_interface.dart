import 'package:get/get.dart';
import 'package:rafeek_app/features/auth/domain/models/register_model.dart';

abstract class AuthRepositoriesInterface {
  Future<Response> register(RegisterModel model);

  Future<Response> login(String email, String password);

  Future<Response> getMe();

  Future<Response> logout();

  Future<bool> saveToken(String token);

  String? getToken();

  Future<bool> clearToken();

  Future<void> saveCredentials(String email, String password);

  Future<void> clearCredentials();

  String getRememberedEmail();

  String getRememberedPassword();

  Future<Response> forgotPassword(String phoneNumber);

  Future<Response> verifyOtp(String phoneNumber, String otp);

  Future<Response> resetPassword(
    String phoneNumber,
    String resetToken,
    String password,
  );

  Future<Response> deleteAccount(String password);

  Future<Response> registerDevice(String token);

  Future<Response> signInWithSocial(String provider);
}
