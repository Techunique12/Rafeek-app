import 'package:get/get.dart';

class ValidateCheck {
  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'name_required'.tr;
    }

    if (value.trim().length < 2) {
      return 'name_invalid'.tr;
    }

    return null;
  }

  static String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'email_required'.tr;
    }

    final email = value.trim();

    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    if (!emailRegex.hasMatch(email)) {
      return 'email_invalid'.tr;
    }

    return null;
  }

  static String? validatePassword(String? value, {String? message}) {
    if (value == null || value.isEmpty) {
      return message?.tr ?? 'password_required'.tr;
    }

    if (value.length < 8) {
      return 'password_invalid'.tr;
    }

    return null;
  }

  static String? validateConfirmPassword(String? value, String? password) {
    if (value == null || value.isEmpty) {
      return 'password_confirmation_required'.tr;
    }

    if (value != password) {
      return 'passwords_do_not_match'.tr;
    }

    return null;
  }

  static String? validateAge(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'age_required'.tr;
    }

    final age = int.tryParse(value.trim());

    if (age == null) {
      return 'age_invalid'.tr;
    }

    if (age < 18 || age > 100) {
      return 'age_range_invalid'.tr;
    }

    return null;
  }
}
