import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/core/app_options/controllers/app_options_controller.dart';
import 'package:rafeek_app/helper/route_helper.dart';
import 'package:rafeek_app/util/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalizationController extends GetxController
    with WidgetsBindingObserver {
  final SharedPreferences prefs;

  LocalizationController({required this.prefs});

  String? _lastDeviceLanguage;

  bool _isNavigating = false;

  Locale get locale {
    final languageCode = prefs.getString(AppConstants.languageKey);

    if (languageCode != null) {
      return Locale(languageCode);
    }

    return _getSupportedDeviceLocale();
  }

  Locale _getSupportedDeviceLocale() {
    final deviceLocale = WidgetsBinding.instance.platformDispatcher.locale;

    if (deviceLocale.languageCode == 'ar' ||
        deviceLocale.languageCode == 'en') {
      return Locale(deviceLocale.languageCode);
    }

    return const Locale('en');
  }

  @override
  void onInit() {
    super.onInit();

    _lastDeviceLanguage =
        WidgetsBinding.instance.platformDispatcher.locale.languageCode;

    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeLocales(List<Locale>? locales) {
    if (locales == null || locales.isEmpty) return;

    final newLanguage = locales.first.languageCode;

    if (newLanguage == _lastDeviceLanguage) return;

    _lastDeviceLanguage = newLanguage;

    // Manual app language has priority
    if (prefs.getString(AppConstants.languageKey) != null) {
      return;
    }

    // Only support Arabic and English
    if (newLanguage != 'ar' && newLanguage != 'en') {
      return;
    }

    _restartNavigation();
  }

  Future<void> _restartNavigation() async {
    if (_isNavigating) return;

    _isNavigating = true;

    try {
      final optionsController = Get.find<AppOptionsController>();

      optionsController.resetLoaded();

      await Get.offAllNamed(RouteHelper.authCheck);
    } finally {
      _isNavigating = false;
    }
  }

  Future<void> changeLanguage(String languageCode) async {
    if (languageCode != 'ar' && languageCode != 'en') {
      return;
    }

    await prefs.setString(AppConstants.languageKey, languageCode);

    Get.updateLocale(Locale(languageCode));
  }

  bool get isArabic => locale.languageCode == 'ar';

  bool get isEnglish => locale.languageCode == 'en';

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }
}
