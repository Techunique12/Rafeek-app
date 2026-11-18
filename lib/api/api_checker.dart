import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/core/widgets/custom_snackbar_widget.dart';

class ApiChecker {
  static void checkApi(Response response, {bool showError = true}) {
    debugPrint(
      '====> API Response: '
      '[${response.statusCode}] ${response.body}',
    );

    // Don't show snackbar.
    if (!showError) {
      return;
    }

    // No Internet
    if (response.statusCode == 0) {
      showCustomSnackBar('no_internet_connection_message'.tr, isError: true);
      return;
    }

    // Timeout
    if (response.statusCode == -1) {
      showCustomSnackBar('connection_timeout'.tr, isError: true);
      return;
    }

    // Unexpected Error
    if (response.statusCode == -2) {
      showCustomSnackBar('something_went_wrong'.tr, isError: true);
      return;
    }

    final String message = response.statusText?.trim() ?? '';

    showCustomSnackBar(
      message.isNotEmpty ? message : 'something_went_wrong'.tr,
      isError: true,
    );
  }
}
