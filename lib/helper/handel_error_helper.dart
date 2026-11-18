import 'package:get/get.dart';

class HandelErrorHelper {
  static String getResetPasswordErrorMessage(String message) {
    switch (message) {
      case 'The new password must be different from your current password.':
        return 'password_same_as_current'.tr;

      default:
        return 'password_reset_failed'.tr;
    }
  }
}
