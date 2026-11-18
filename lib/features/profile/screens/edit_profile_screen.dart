import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:phone_form_field/phone_form_field.dart';

import 'package:rafeek_app/core/app_options/controllers/app_options_controller.dart';
import 'package:rafeek_app/core/enums/gender_enum.dart';
import 'package:rafeek_app/core/widgets/country_picker_field.dart';
import 'package:rafeek_app/core/widgets/custom_dropdown_field.dart';
import 'package:rafeek_app/core/widgets/custom_phone_field.dart';
import 'package:rafeek_app/core/widgets/custom_snackbar_widget.dart';
import 'package:rafeek_app/core/widgets/custom_text_buttom.dart';
import 'package:rafeek_app/core/widgets/custom_text_field.dart';
import 'package:rafeek_app/features/auth/controllers/auth_controller.dart';
import 'package:rafeek_app/features/profile/controllers/profile_controller.dart';
import 'package:rafeek_app/helper/validate_check.dart';
import 'package:rafeek_app/util/dimensions.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final GlobalKey<FormState> _formState = GlobalKey<FormState>();

  late final PhoneController _phoneController;

  late final TextEditingController nameController;
  late final TextEditingController emailController;
  late final TextEditingController ageController;
  late final TextEditingController heightController;
  late final TextEditingController weightController;

  Map<String, dynamic> _initialValues = {};

  Gender? gender;
  String weightUnit = 'kg';
  String country = 'EG';
  String? goal;
  String? activityLevel;

  @override
  void initState() {
    super.initState();

    final user = Get.find<AuthController>().user;

    nameController = TextEditingController(text: user?.name ?? '');
    emailController = TextEditingController(text: user?.email ?? '');
    ageController = TextEditingController(text: user?.age?.toString() ?? '');
    heightController = TextEditingController(
      text: user?.height?.toString() ?? '',
    );

    weightUnit = user?.weightUnit?.toLowerCase() == 'lbs' ? 'lbs' : 'kg';

    weightController = TextEditingController(
      text: (user?.weightInUnit ?? user?.weight)?.toString() ?? '',
    );

    gender = user?.gender;
    goal = user?.goal;
    activityLevel = user?.activityLevel;
    country = user?.country.isNotEmpty == true ? user!.country : 'EG';

    _phoneController = PhoneController(
      initialValue: const PhoneNumber(isoCode: IsoCode.EG, nsn: ''),
    );

    _loadPhoneNumber(user?.phoneNumber ?? '', user?.country ?? 'EG');

    // Save original values after initializing all fields.
    _initialValues = _getCurrentValues();
  }

  @override
  void dispose() {
    _phoneController.dispose();
    nameController.dispose();
    emailController.dispose();
    ageController.dispose();
    heightController.dispose();
    weightController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GetBuilder<ProfileController>(
      builder: (profileController) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              'edit_profile'.tr,
              style: TextStyle(
                fontSize: Dimensions.fontSizeLarge.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: Dimensions.paddingSizeDefault.w,
                vertical: 8.h,
              ),
              child: CustomButtonWidget(
                onPressed: () => _saveProfile(profileController),
                buttonText: 'save_changes'.tr,
                width: Dimensions.buttonWidth.w,
                height: Dimensions.buttonHeight.h,
                radius: Dimensions.radiusExtraLarge.r,
                isLoading: profileController.isUpdating,
              ),
            ),
          ),
          body: Form(
            key: _formState,
            child: ListView(
              padding: EdgeInsets.all(Dimensions.paddingSizeDefault.w),
              children: [
                CustomTextField(
                  label: 'name'.tr,
                  hint: 'enter_your_name'.tr,
                  controller: nameController,
                  prefixIcon: Icons.person_2_outlined,
                  keyboardType: TextInputType.name,
                  textInputAction: TextInputAction.next,
                  required: true,
                ),
                SizedBox(height: 16.h),

                CustomTextField(
                  label: 'email'.tr,
                  hint: 'enter_your_email'.tr,
                  controller: emailController,
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  required: true,
                  validator: ValidateCheck.validateEmail,
                ),
                SizedBox(height: 16.h),

                CustomPhoneField(
                  required: true,
                  phoneController: _phoneController,
                ),
                SizedBox(height: 16.h),

                CountryPickerField(
                  country: country,
                  onCountryChanged: (countryCode) {
                    setState(() {
                      country = countryCode;
                    });
                  },
                ),
                SizedBox(height: 16.h),

                CustomTextField(
                  label: 'age'.tr,
                  controller: ageController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  required: true,
                  suffixWidget: Padding(
                    padding: EdgeInsetsDirectional.only(end: 12.w),
                    child: Center(
                      widthFactor: 1,
                      child: Text(
                        'years'.tr,
                        style: TextStyle(
                          fontSize: Dimensions.fontSizeDefault.sp,
                          color: theme.textTheme.bodyLarge?.color,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 16.h),

                Text(
                  'gender'.tr,
                  style: TextStyle(fontSize: Dimensions.fontSizeDefault.sp),
                ),
                SizedBox(height: 6.h),

                _buildGenderWidget(context),
                SizedBox(height: 16.h),

                CustomTextField(
                  label: 'height'.tr,
                  controller: heightController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textInputAction: TextInputAction.next,
                  required: true,
                  suffixWidget: Padding(
                    padding: EdgeInsetsDirectional.only(end: 12.w),
                    child: Center(
                      widthFactor: 1,
                      child: Text(
                        'cm'.tr,
                        style: TextStyle(
                          fontSize: Dimensions.fontSizeDefault.sp,
                          color: theme.textTheme.bodyLarge?.color,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 16.h),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: CustomTextField(
                        label: 'weight'.tr,
                        controller: weightController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        textInputAction: TextInputAction.next,
                        required: true,
                      ),
                    ),
                    Container(
                      height: 46.h,
                      width: 87.w,
                      margin: EdgeInsetsDirectional.only(start: 12.w),
                      decoration: BoxDecoration(
                        color: theme.inputDecorationTheme.fillColor,
                        borderRadius: BorderRadius.circular(
                          Dimensions.radiusExtraLarge.r,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: PopupMenuButton<String>(
                        position: PopupMenuPosition.under,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            Dimensions.radiusLarge.r,
                          ),
                        ),
                        initialValue: weightUnit,
                        onSelected: _changeWeightUnit,
                        itemBuilder: (context) => [
                          PopupMenuItem(value: 'kg', child: Text('kg'.tr)),
                          PopupMenuItem(value: 'lbs', child: Text('lbs'.tr)),
                        ],
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              ' ${weightUnit.tr} ',
                              style: TextStyle(
                                fontSize: Dimensions.fontSizeDefault.sp,
                              ),
                            ),
                            Icon(
                              Icons.keyboard_arrow_down,
                              size: Dimensions.iconSizeDefault.sp,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),

                GetBuilder<AppOptionsController>(
                  builder: (appOptionsController) {
                    if (appOptionsController.isLoading &&
                        appOptionsController.goals.isEmpty) {
                      return const Center(
                        child: CircularProgressIndicator.adaptive(),
                      );
                    }

                    final goals = appOptionsController.goals;

                    if (goals.isEmpty) {
                      return const SizedBox.shrink();
                    }

                    // Ensure initialValue exists in dropdown items.
                    final selectedGoal = goals.any((item) => item.id == goal)
                        ? goal
                        : null;

                    return CustomDropdownFormField(
                      key: ValueKey('goal-${selectedGoal ?? ''}'),
                      initialValue: selectedGoal,
                      label: '${'goal'.tr} *',
                      items: goals.map((item) {
                        return DropdownMenuItem<String>(
                          value: item.id,
                          child: Text(
                            item.name,
                            style: TextStyle(
                              fontSize: Dimensions.fontSizeSmall.sp,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          goal = value;
                        });
                      },
                    );
                  },
                ),
                SizedBox(height: 16.h),

                GetBuilder<AppOptionsController>(
                  builder: (appOptionsController) {
                    return CustomDropdownFormField(
                      key: ValueKey('activity-${activityLevel ?? ''}'),
                      initialValue: activityLevel,
                      label: 'activity_level'.tr,
                      items: appOptionsController.activityLevels
                          .map(
                            (item) => DropdownMenuItem<String>(
                              value: item.key,
                              child: Text(
                                item.label,
                                style: TextStyle(
                                  fontSize: Dimensions.fontSizeSmall.sp,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          activityLevel = value;
                        });
                      },
                    );
                  },
                ),
                SizedBox(height: 24.h),
              ],
            ),
          ),
        );
      },
    );
  }

  // Load the saved phone number into PhoneController.
  void _loadPhoneNumber(String phone, String countryCode) {
    final normalizedPhone = phone.trim();

    if (normalizedPhone.isEmpty) return;

    try {
      final internationalPhone = normalizedPhone.startsWith('00')
          ? '+${normalizedPhone.substring(2)}'
          : normalizedPhone;

      if (internationalPhone.startsWith('+')) {
        _phoneController.value = PhoneNumber.parse(internationalPhone);
        return;
      }

      final isoCode = IsoCode.values.firstWhere(
        (code) => code.name.toUpperCase() == countryCode.toUpperCase(),
        orElse: () => IsoCode.EG,
      );

      _phoneController.value = PhoneNumber(
        isoCode: isoCode,
        nsn: normalizedPhone.replaceAll(RegExp(r'\D'), ''),
      );
    } catch (e) {
      debugPrint('Failed to parse phone number: $e');
    }
  }

  String get _currentPhone {
    final phone = _phoneController.value;

    if (phone.nsn.trim().isEmpty) {
      return '';
    }

    return phone.international;
  }

  // Convert the entered weight to KG for comparison.
  double? _weightInKg(String value, String unit) {
    final weight = double.tryParse(value.trim());

    if (weight == null) return null;

    return unit == 'lbs' ? weight / 2.2046226218 : weight;
  }

  // Collect the current values.
  Map<String, dynamic> _getCurrentValues() {
    return {
      'name': nameController.text.trim(),
      'email': emailController.text.trim(),
      'phone': _currentPhone,
      'country': country,
      'age': ageController.text.trim(),
      'gender': gender,
      'height': heightController.text.trim(),
      'weight': _weightInKg(weightController.text, weightUnit),
      'goal': goal,
      'activityLevel': activityLevel,
    };
  }

  // Check whether any profile value has changed.
  bool _hasChanges() {
    final currentValues = _getCurrentValues();

    for (final key in currentValues.keys) {
      final current = currentValues[key];
      final initial = _initialValues[key];

      if (key == 'weight') {
        if (current == null && initial == null) continue;
        if (current == null || initial == null) return true;

        if ((current as double) - (initial as double).abs() > 0.01) {
          return true;
        }

        continue;
      }

      if (current != initial) {
        return true;
      }
    }

    return false;
  }

  void _changeWeightUnit(String newUnit) {
    if (newUnit == weightUnit) return;

    final currentWeight = double.tryParse(weightController.text.trim());

    setState(() {
      if (currentWeight != null) {
        if (weightUnit == 'kg' && newUnit == 'lbs') {
          weightController.text = (currentWeight * 2.2046226218)
              .toStringAsFixed(1);
        } else if (weightUnit == 'lbs' && newUnit == 'kg') {
          weightController.text = (currentWeight / 2.2046226218)
              .toStringAsFixed(1);
        }
      }

      weightUnit = newUnit;
    });
  }

  Future<void> _saveProfile(ProfileController profileController) async {
    // No API request if nothing changed.
    if (!_hasChanges()) {
      showCustomSnackBar('no_changes_to_save'.tr);
      return;
    }

    if (!(_formState.currentState?.validate() ?? false)) {
      return;
    }
    final authController = Get.find<AuthController>();
    final currentUser = authController.user;

    if (currentUser == null) return;

    final age = int.tryParse(ageController.text.trim());
    final height = double.tryParse(heightController.text.trim());
    final weight = double.tryParse(weightController.text.trim());

    if (age == null ||
        age <= 0 ||
        height == null ||
        height <= 0 ||
        weight == null ||
        weight <= 0) {
      showCustomSnackBar('please_enter_valid_data'.tr);
      return;
    }

    if (_currentPhone.isEmpty) {
      showCustomSnackBar('please_enter_valid_data'.tr);
      return;
    }

    final updatedUser = currentUser.copyWith(
      name: nameController.text.trim(),
      email: emailController.text.trim(),
      phoneNumber: _currentPhone,
      country: country,
      age: age,
      gender: gender,
      height: height,
      weight: double.parse(weight.toStringAsFixed(2)),
      weightUnit: weightUnit,
      goal: goal,
      activityLevel: activityLevel,
    );

    await profileController.updateProfile(updatedUser);

    if (!mounted) return;

    // Update the baseline after saving.
    setState(() {
      _initialValues = _getCurrentValues();
    });
  }

  Widget _buildGenderWidget(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.inputDecorationTheme.fillColor;

    return RadioGroup<Gender>(
      groupValue: gender,
      onChanged: (value) {
        setState(() {
          gender = value;
        });
      },
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: Dimensions.paddingSizeDefault,
              ),
              decoration: BoxDecoration(
                color: color,
                border: Border.all(
                  color: theme.disabledColor.withValues(alpha: 0.5),
                ),
                borderRadius: BorderRadius.circular(
                  Dimensions.radiusExtraLarge.r,
                ),
              ),
              child: RadioListTile<Gender>(
                value: Gender.male,
                title: Text('male'.tr),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: Dimensions.paddingSizeDefault,
              ),
              decoration: BoxDecoration(
                color: color,
                border: Border.all(
                  color: theme.disabledColor.withValues(alpha: 0.5),
                ),
                borderRadius: BorderRadius.circular(
                  Dimensions.radiusExtraLarge.r,
                ),
              ),
              child: RadioListTile<Gender>(
                value: Gender.female,
                title: Text('female'.tr),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
