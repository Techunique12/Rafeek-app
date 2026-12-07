import 'package:get/get.dart';
import 'package:rafeek_app/api/api_client.dart';
import 'package:rafeek_app/features/auth/domain/models/register_model.dart';
import 'package:rafeek_app/features/auth/domain/repositories/auth_repositories_interface.dart';
import 'package:rafeek_app/features/auth/services/google_sign_in_service.dart';
import 'package:rafeek_app/helper/device_helper.dart';
import 'package:rafeek_app/util/app_constants.dart';

class AuthRepositories implements AuthRepositoriesInterface {
  final ApiClient apiClient;

  final GoogleSignInService googleSignInService;

  AuthRepositories({
    required this.apiClient,
    required this.googleSignInService,
  });
  @override
  Future<Response> register(RegisterModel model) async {
    final deviceName = await DeviceHelper.getDeviceName();

    final modelWithDevice = model.copyWith(deviceName: deviceName);

    return apiClient.postData(AppConstants.register, modelWithDevice.toJson());
  }

  @override
  Future<Response> login(String email, String password) async {
    final deviceName = await DeviceHelper.getDeviceName();

    return apiClient.postData(AppConstants.login, {
      'email': email,
      'password': password,
      'device_name': deviceName,
    });
  }

  @override
  Future<Response> getMe() {
    return apiClient.getData(AppConstants.me, handleError: false);
  }

  @override
  Future<Response> logout() {
    return apiClient.postData(AppConstants.logout, {}, handleError: false);
  }

  @override
  Future<bool> saveToken(String token) async {
    apiClient.updateHeader(token);
    return apiClient.sharedPreferences.setString(AppConstants.token, token);
  }

  @override
  String? getToken() {
    return apiClient.sharedPreferences.getString(AppConstants.token);
  }

  @override
  Future<bool> clearToken() async {
    apiClient.updateHeader(null);

    return apiClient.sharedPreferences.remove(AppConstants.token);
  }

  @override
  Future<void> saveCredentials(String username, String password) {
    return Future.wait([
      apiClient.sharedPreferences.setString(
        AppConstants.rememberedEmail,
        username,
      ),
      apiClient.sharedPreferences.setString(
        AppConstants.rememberedPassword,
        password,
      ),
    ]);
  }

  @override
  Future<void> clearCredentials() {
    return Future.wait([
      apiClient.sharedPreferences.remove(AppConstants.rememberedEmail),
      apiClient.sharedPreferences.remove(AppConstants.rememberedPassword),
    ]);
  }

  @override
  String getRememberedEmail() {
    return apiClient.sharedPreferences.getString(
          AppConstants.rememberedEmail,
        ) ??
        '';
  }

  @override
  String getRememberedPassword() {
    return apiClient.sharedPreferences.getString(
          AppConstants.rememberedPassword,
        ) ??
        '';
  }

  @override
  Future<Response> forgotPassword(String phoneNumber) {
    return apiClient.postData(AppConstants.forgotPassword, {
      'phone_number': phoneNumber,
    });
  }

  @override
  Future<Response> verifyOtp(String phoneNumber, String otp) {
    return apiClient.postData(AppConstants.verifyOtp, {
      'phone_number': phoneNumber,
      'otp': otp,
    });
  }

  @override
  Future<Response> resetPassword(
    String phoneNumber,
    String resetToken,
    String password,
  ) {
    return apiClient.postData(AppConstants.resetPassword, {
      'phone_number': phoneNumber,
      'reset_token': resetToken,
      'password': password,
      "password_confirmation": password,
    });
  }

  @override
  Future<Response> deleteAccount(String password) {
    return apiClient.deleteData(
      AppConstants.deleteAccount,
      body: {'password': password},
    );
  }

  @override
  Future<Response<dynamic>> registerDevice(String token) {
    String platform = GetPlatform.isAndroid ? 'android' : 'ios';
    return apiClient.postData(AppConstants.devices, {
      'token': token,
      'platform': platform,
    });
  }

  @override
  Future<Response<dynamic>> signInWithSocial(String provider) async {
    Map<String, dynamic>? data;

    switch (provider) {
      case 'google':
        data = await googleSignInService.signIn();
        break;

      case 'apple':
        // data = await appleSignInService.signIn();
        break;

      default:
        throw Exception('Unsupported provider');
    }

    if (data == null) {
      throw Exception('Login cancelled');
    }

    final String? idToken = data['idToken'];

    if (idToken == null || idToken.isEmpty) {
      throw Exception('Unable to get ID token');
    }

    final String? name = data['name'];

    final deviceName = await DeviceHelper.getDeviceName();

    return apiClient.postData(AppConstants.social, {
      'provider': provider,
      'id_token': idToken,
      'name': name,
      'device_name': deviceName,
    });
  }
}
