import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/core/enums/social_login_type.dart';

import 'package:rafeek_app/core/widgets/custom_text_buttom.dart';
import 'package:rafeek_app/core/widgets/custom_text_field.dart';
import 'package:rafeek_app/features/auth/controllers/auth_controller.dart';
import 'package:rafeek_app/features/auth/widgets/social_login_widget.dart';
import 'package:rafeek_app/helper/route_helper.dart';
import 'package:rafeek_app/helper/validate_check.dart';
import 'package:rafeek_app/util/dimensions.dart';
import 'package:rafeek_app/util/images.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final AuthController authController;

  late final TextEditingController emailController;
  late final TextEditingController passwordController;

  final GlobalKey<FormState> _formState = GlobalKey<FormState>();

  bool _useRememberedAccount = false;

  bool get isUsingRememberedCredentials {
    return _useRememberedAccount &&
        authController.rememberedEmail.isNotEmpty &&
        authController.rememberedPassword.isNotEmpty;
  }

  @override
  void initState() {
    super.initState();

    authController = Get.find<AuthController>();

    emailController = TextEditingController(
      text: authController.rememberedEmail,
    );

    passwordController = TextEditingController(
      text: authController.rememberedPassword,
    );

    _useRememberedAccount =
        authController.rememberedEmail.trim().isNotEmpty &&
        authController.rememberedPassword.isNotEmpty;
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GetBuilder<AuthController>(
        builder: (authController) {
          final bool remembered = isUsingRememberedCredentials;

          return IgnorePointer(
            ignoring: authController.isLoading,
            child: Stack(
              children: [
                ShaderMask(
                  shaderCallback: (rect) {
                    return const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.white, Colors.white, Colors.transparent],
                      stops: [0.0, 0.05, 0.3],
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

                SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: Dimensions.paddingSizeExtraLarge.w,
                    vertical: 20.h,
                  ),
                  child: Form(
                    key: _formState,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 60.h),

                        Container(
                          height: 65.w,
                          width: 65.w,
                          margin: EdgeInsets.only(bottom: 10.h),
                          padding: EdgeInsets.all(15.w),
                          decoration: BoxDecoration(
                            color: Theme.of(context).primaryColor,
                            borderRadius: BorderRadius.circular(
                              Dimensions.radiusLarge,
                            ),
                          ),
                          child: Image.asset(Images.layer, fit: BoxFit.contain),
                        ),

                        Text(
                          'login'.tr,
                          style: TextStyle(
                            fontSize: Dimensions.fontSizeExtraOverLarge.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        SizedBox(height: 10.h),

                        Text(
                          'onboarding_description'.tr,
                          style: TextStyle(
                            fontSize: Dimensions.fontSizeSmall.sp,
                          ),
                        ),

                        SizedBox(height: 30.h),

                        // Email
                        CustomTextField(
                          label: 'email'.tr,
                          hint: 'enter_your_email'.tr,
                          controller: emailController,
                          required: true,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          prefixIcon: Icons.email_outlined,
                          validator: ValidateCheck.validateEmail,
                          onChanged: _onEmailChanged,
                        ),
                        SizedBox(height: 12.h),

                        // Remembered account
                        if (remembered) ...[
                          Container(
                            padding: EdgeInsets.all(16.w),
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).primaryColor.withValues(alpha: 0.07),
                              borderRadius: BorderRadius.circular(14.r),
                              border: Border.all(
                                color: Theme.of(
                                  context,
                                ).primaryColor.withValues(alpha: 0.2),
                              ),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 42.w,
                                      height: 42.w,
                                      decoration: BoxDecoration(
                                        color: Theme.of(
                                          context,
                                        ).primaryColor.withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(
                                          12.r,
                                        ),
                                      ),
                                      child: Icon(
                                        Icons.person_outline_rounded,
                                        color: Theme.of(context).primaryColor,
                                        size: 23.sp,
                                      ),
                                    ),

                                    SizedBox(width: 12.w),

                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'welcome_back'.tr,
                                            style: TextStyle(
                                              fontSize:
                                                  Dimensions.fontSizeDefault.sp,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),

                                          SizedBox(height: 3.h),

                                          Text(
                                            'your_login_details_are_saved'.tr,
                                            style: TextStyle(
                                              fontSize:
                                                  Dimensions.fontSizeSmall.sp,
                                              color: Theme.of(
                                                context,
                                              ).hintColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    Icon(
                                      Icons.check_circle_rounded,
                                      color: Colors.green,
                                      size: 22.sp,
                                    ),
                                  ],
                                ),

                                SizedBox(height: 14.h),

                                CustomButtonWidget(
                                  onPressed: _login,
                                  width: 155.w,
                                  height: Dimensions.buttonHeight.h,
                                  buttonText: 'continue'.tr,
                                  icon: Icons.arrow_back,
                                  isLoading: authController.isLoading,
                                ),

                                SizedBox(height: 8.h),

                                CustomButtonWidget(
                                  transparent: true,
                                  onPressed: _useAnotherAccount,
                                  buttonText: 'use_another_account'.tr,
                                  fontSize: Dimensions.fontSizeSmall.sp,
                                  textColor: Theme.of(context).primaryColor,
                                ),
                              ],
                            ),
                          ),
                        ] else ...[
                          // Password
                          CustomTextField(
                            label: 'password'.tr,
                            hint: 'enter_your_password'.tr,
                            controller: passwordController,
                            required: true,
                            keyboardType: TextInputType.visiblePassword,
                            textInputAction: TextInputAction.done,
                            obscureText: true,
                            prefixIcon: Icons.remove_red_eye_outlined,
                            validator: ValidateCheck.validatePassword,
                          ),

                          SizedBox(height: 12.h),

                          // Remember me and forgot password
                          Row(
                            children: [
                              Checkbox(
                                value: authController.isRememberMe,
                                onChanged: (value) {
                                  authController.toggleRememberMe();
                                },
                              ),

                              Text(
                                'remember_me'.tr,
                                style: TextStyle(
                                  fontSize: Dimensions.fontSizeSmall.sp,
                                ),
                              ),

                              const Spacer(),

                              CustomButtonWidget(
                                transparent: true,
                                onPressed: () =>
                                    Get.toNamed(RouteHelper.forgotPassword),
                                buttonText: 'forgot_password'.tr,
                                fontSize: Dimensions.fontSizeSmall.sp,
                              ),
                            ],
                          ),

                          SizedBox(height: 15.h),

                          CustomButtonWidget(
                            onPressed: _login,
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            height: Dimensions.buttonHeight.h,
                            width: Dimensions.buttonWidth.w,
                            buttonText: 'login'.tr,
                            icon: Icons.arrow_forward,
                            isLoading: authController.isLoading,
                          ),
                        ],

                        SizedBox(height: 25.h),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SocialLoginWidget(image: Images.apple),
                            SizedBox(width: 17.w),
                            SocialLoginWidget(
                              image: Images.google,
                              onTap: () => authController.signInWithSocial(
                                provider: SocialLoginType.google,
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 20.h),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'do_not_have_account'.tr,
                              style: TextStyle(
                                color: Theme.of(
                                  context,
                                ).textTheme.bodyMedium?.color,
                                fontSize: Dimensions.fontSizeSmall.sp,
                              ),
                            ),

                            CustomButtonWidget(
                              onPressed: () =>
                                  Get.toNamed(RouteHelper.register),
                              buttonText: 'create_account'.tr,
                              textColor: Theme.of(context).primaryColor,
                              fontSize: Dimensions.fontSizeSmall.sp,
                              padding: EdgeInsets.symmetric(horizontal: 4.w),
                              transparent: true,
                              decoration: TextDecoration.underline,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _useAnotherAccount() {
    setState(() {
      _useRememberedAccount = false;
      emailController.clear();
      passwordController.clear();
    });
  }

  void _onEmailChanged(String value) {
    final isRememberedEmail =
        value.trim().toLowerCase() ==
        authController.rememberedEmail.trim().toLowerCase();

    if (_useRememberedAccount && !isRememberedEmail) {
      setState(() {
        _useRememberedAccount = false;
        passwordController.clear();
      });
    }
  }

  Future<void> _login() async {
    if (!isUsingRememberedCredentials && !_formState.currentState!.validate()) {
      return;
    }

    await authController.login(
      email: emailController.text.trim(),
      password: passwordController.text,
      isRememberMe: isUsingRememberedCredentials
          ? null
          : authController.isRememberMe,
    );
  }
}
