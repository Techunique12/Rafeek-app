import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:phone_form_field/phone_form_field.dart';
import 'package:rafeek_app/core/app_options/controllers/app_options_controller.dart';
import 'package:rafeek_app/core/widgets/country_picker_field.dart';
import 'package:rafeek_app/core/widgets/custom_dropdown_field.dart';
import 'package:rafeek_app/core/widgets/custom_phone_field.dart';
import 'package:rafeek_app/core/widgets/custom_snackbar_widget.dart';

import 'package:rafeek_app/core/widgets/custom_text_buttom.dart';
import 'package:rafeek_app/core/widgets/custom_text_field.dart';
import 'package:rafeek_app/features/auth/controllers/auth_controller.dart';
import 'package:rafeek_app/features/auth/domain/models/register_model.dart';
import 'package:rafeek_app/features/auth/screens/legal_information_sheet.dart';
import 'package:rafeek_app/features/auth/widgets/social_login_widget.dart';
import 'package:rafeek_app/helper/validate_check.dart';
import 'package:rafeek_app/util/dimensions.dart';
import 'package:rafeek_app/util/images.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final GlobalKey<FormState> _formState = GlobalKey<FormState>();
  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();
  String country = '';
  String systemType = '';
  bool acceptedTerms = false;
  String? _emailServerError;
  String? _phoneServerError;

  final PhoneController phoneController = PhoneController(
    initialValue: const PhoneNumber(isoCode: IsoCode.EG, nsn: ''),
  );

  @override
  dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GetBuilder<AuthController>(
        builder: (authController) {
          return Stack(
            children: [
              ShaderMask(
                shaderCallback: (rect) {
                  return LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.white, Colors.white, Colors.transparent],
                    stops: const [0.0, 0.05, 0.3],
                  ).createShader(rect);
                },
                blendMode: BlendMode.dstIn,
                child: Image.asset(
                  Images.loginBackground,
                  width: 375.w,
                  height: 812.h,
                  fit: BoxFit.cover,
                ),
              ),

              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: Dimensions.paddingSizeExtraLarge.w,
                  vertical: 20.h,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 60.h),
                    Container(
                      height: 65.w,
                      width: 65.w,
                      margin: EdgeInsets.only(bottom: 10.h),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor,
                        image: DecorationImage(image: AssetImage(Images.layer)),
                        borderRadius: BorderRadius.circular(
                          Dimensions.radiusLarge,
                        ),
                      ),
                    ),

                    Text(
                      'create_account'.tr,
                      style: TextStyle(
                        fontSize: Dimensions.fontSizeExtraOverLarge.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Text(
                      'onboarding_description'.tr,
                      style: TextStyle(fontSize: Dimensions.fontSizeSmall),
                    ),

                    Expanded(
                      child: Form(
                        key: _formState,
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              CustomTextField(
                                label: 'name'.tr,
                                hint: 'enter_your_name'.tr,
                                controller: nameController,
                                required: true,
                                keyboardType: TextInputType.name,
                                textInputAction: TextInputAction.next,
                                prefixIcon: Icons.person_outline,
                                validator: ValidateCheck.validateName,
                              ),
                              SizedBox(height: 12.h),

                              CustomTextField(
                                label: 'email'.tr,
                                hint: 'enter_your_email'.tr,
                                controller: emailController,
                                required: true,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                prefixIcon: Icons.email_outlined,
                                validator: (value) {
                                  final error = ValidateCheck.validateEmail(
                                    value,
                                  );
                                  return error ?? _emailServerError;
                                },
                                onChanged: (_) {
                                  if (_emailServerError != null) {
                                    setState(() => _emailServerError = null);
                                  }
                                },
                              ),
                              SizedBox(height: 12.h),

                              CustomTextField(
                                label: 'password'.tr,
                                hint: 'enter_your_password'.tr,
                                controller: passwordController,
                                required: true,
                                keyboardType: TextInputType.visiblePassword,
                                textInputAction: TextInputAction.next,
                                obscureText: true,
                                prefixIcon: Icons.remove_red_eye_outlined,
                                validator: ValidateCheck.validatePassword,
                              ),

                              SizedBox(height: 12.h),

                              CustomTextField(
                                label: 'confirm_password'.tr,
                                hint: 'enter_confirm_password'.tr,
                                controller: confirmPasswordController,
                                required: true,
                                keyboardType: TextInputType.visiblePassword,
                                textInputAction: TextInputAction.next,
                                obscureText: true,
                                prefixIcon: Icons.remove_red_eye_outlined,
                                validator: (value) =>
                                    ValidateCheck.validateConfirmPassword(
                                      value,
                                      passwordController.text,
                                    ),
                              ),
                              SizedBox(height: 12.h),
                              CustomPhoneField(
                                phoneController: phoneController,
                                required: true,
                                serverError: _phoneServerError,
                                onChanged: (_) {
                                  if (_phoneServerError != null) {
                                    setState(() {
                                      _phoneServerError = null;
                                    });
                                  }
                                },
                              ),

                              SizedBox(height: 12.h),
                              CountryPickerField(
                                country: country,
                                onCountryChanged: (countryCode) {
                                  setState(() {
                                    country = countryCode;
                                  });
                                },
                              ),
                              SizedBox(height: 12.h),
                              GetBuilder<AppOptionsController>(
                                builder: (appOptions) {
                                  return CustomDropdownFormField<String>(
                                    label: 'diet_plan'.tr,
                                    hint: 'choose_your_diet'.tr,
                                    icon: Icons.dns_outlined,
                                    validator: (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return 'please_select_diet_plan'.tr;
                                      }
                                      return null;
                                    },
                                    required: true,
                                    items: appOptions.systemTypes
                                        .map(
                                          (e) => DropdownMenuItem(
                                            value: e.key,
                                            child: Text(
                                              e.label,
                                              style: TextStyle(
                                                fontSize:
                                                    Dimensions.fontSizeSmall.sp,
                                              ),
                                            ),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (value) {
                                      setState(() {
                                        systemType = value!;
                                      });
                                    },
                                  );
                                },
                              ),
                              SizedBox(height: 12.h),
                              Row(
                                children: [
                                  Checkbox(
                                    value: acceptedTerms,
                                    onChanged: (value) {
                                      setState(() {
                                        acceptedTerms = value ?? false;
                                      });
                                    },
                                  ),
                                  _buildTermsWidget(),
                                ],
                              ),
                              SizedBox(height: 12.h),

                              CustomButtonWidget(
                                onPressed: () => _register(authController),
                                padding: EdgeInsets.symmetric(vertical: 12.h),
                                height: Dimensions.buttonHeight.h,
                                width: Dimensions.buttonWidth.w,
                                buttonText: 'create_account'.tr,
                                icon: Icons.arrow_forward,
                                isLoading: authController.isLoading,
                              ),

                              SizedBox(height: 25.h),

                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SocialLoginWidget(image: Images.apple),
                                  SizedBox(width: 17.w),
                                  SocialLoginWidget(image: Images.google),
                                ],
                              ),

                              SizedBox(height: 30.h),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'already_have_account'.tr,
                                    style: TextStyle(
                                      color: Theme.of(
                                        context,
                                      ).textTheme.bodyMedium?.color,
                                      fontSize: Dimensions.fontSizeSmall.sp,
                                    ),
                                  ),
                                  CustomButtonWidget(
                                    onPressed: () => Get.back(),
                                    buttonText: 'login'.tr,
                                    textColor: Theme.of(context).primaryColor,
                                    fontSize: Dimensions.fontSizeSmall.sp,
                                    transparent: true,
                                    decoration: TextDecoration.underline,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 5.w,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTermsWidget() {
    return CustomButtonWidget(
      onPressed: () {
        Get.bottomSheet(
          const LegalInformationSheet(),
          isScrollControlled: true,
          ignoreSafeArea: false,
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(Dimensions.radiusDefault.r),
            ),
          ),
        );
      },
      buttonText: 'agree_to_terms'.tr,
      fontSize: Dimensions.fontSizeExtraSmall.sp,
      decoration: TextDecoration.underline,
      transparent: true,
      padding: EdgeInsets.zero,
    );
  }

  void _register(AuthController authController) async {
    final isFormValid = _formState.currentState!.validate();

    if (!isFormValid) return;

    if (!acceptedTerms) {
      showCustomSnackBar('please_accept_terms'.tr);
      return;
    }
    RegisterModel model = RegisterModel(
      name: nameController.text,
      email: emailController.text,
      password: passwordController.text,
      passwordConfirmation: confirmPasswordController.text,
      phoneNumber: phoneController.value.international,
      country: country,
      systemType: systemType,
      terms: acceptedTerms,
    );
    final errors = await authController.register(model);

    if (!mounted) return;

    if (errors != null && errors.isNotEmpty) {
      setState(() {
        _emailServerError = errors['email'];
        _phoneServerError = errors['phone_number'];
      });

      _formState.currentState?.validate();
    }
  }
}
