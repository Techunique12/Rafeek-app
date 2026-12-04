import 'package:country_search/country_search.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:rafeek_app/core/localization/app_translations.dart';
import 'package:rafeek_app/core/localization/localization_controller.dart';
import 'package:rafeek_app/core/theme/app_theme.dart';
import 'package:rafeek_app/core/widgets/screen_util_wrapper.dart';
import 'package:rafeek_app/firebase_options.dart';
import 'package:rafeek_app/helper/get_di.dart' as di;
import 'package:rafeek_app/helper/route_helper.dart';
import 'package:rafeek_app/util/app_constants.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  await di.init();

  runApp(
    DevicePreview(enabled: !kReleaseMode, builder: (context) => const MyApp()),
  );
}

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  debugPrint('Background notification: ${message.messageId}');
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LocalizationController>(
      builder: (localizationController) {
        return GetMaterialApp(
          debugShowCheckedModeBanner: false,
          locale: localizationController.locale,
          title: AppConstants.appName.tr,
          fallbackLocale: AppConstants.languages[0].language,
          useInheritedMediaQuery: true,
          builder: (context, child) {
            return DevicePreview.appBuilder(
              context,
              ScreenUtilWrapper(child: child ?? const SizedBox.shrink()),
            );
          },
          localizationsDelegates: const [
            CountryLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('ar'), Locale('en')],
          initialRoute: RouteHelper.authCheck,
          getPages: RouteHelper.routes,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          translations: AppTranslations(),
        );
      },
    );
  }
}
