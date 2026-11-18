import 'package:get/get.dart';
import 'package:rafeek_app/core/localization/language/ar.dart';
import 'package:rafeek_app/core/localization/language/en.dart';

class AppTranslations extends Translations {
  @override
  Map<String, Map<String, String>> get keys => {'en': en, 'ar': ar};
}
