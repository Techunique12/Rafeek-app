import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/core/widgets/custom_text_buttom.dart';
import 'package:rafeek_app/core/widgets/custom_text_field.dart';
import 'package:rafeek_app/features/auth/controllers/auth_controller.dart';
import 'package:rafeek_app/helper/validate_check.dart';
import 'package:rafeek_app/util/dimensions.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  TextEditingController passwordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'new_password'.tr,
          style: TextStyle(
            fontSize: Dimensions.fontSizeLarge.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: GetBuilder<AuthController>(
        builder: (authController) {
          return Padding(
            padding: EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSizeDefault.w,
              vertical: Dimensions.paddingSizeDefault.h,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  CustomTextField(
                    label: 'password'.tr,
                    hint: 'enter_your_password'.tr,
                    controller: passwordController,
                    required: true,
                    keyboardType: TextInputType.visiblePassword,
                    obscureText: true,
                    prefixIcon: Icons.remove_red_eye_outlined,
                    validator: ValidateCheck.validatePassword,
                  ),
                  SizedBox(height: 15.h),
                  CustomTextField(
                    label: 'confirm_password'.tr,
                    hint: 'enter_confirm_password'.tr,
                    controller: confirmPasswordController,
                    required: true,
                    keyboardType: TextInputType.visiblePassword,
                    obscureText: true,
                    prefixIcon: Icons.remove_red_eye_outlined,
                    validator: (value) => ValidateCheck.validateConfirmPassword(
                      value,
                      passwordController.text,
                    ),
                  ),
                  Spacer(),
                  CustomButtonWidget(
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        final arguments = Get.arguments as Map<String, dynamic>;

                        final resetToken = arguments['token'] as String;
                        final phoneNumber = arguments['phone'] as String;

                        await authController.resetPassword(
                          phoneNumber: phoneNumber,
                          resetToken: resetToken,
                          password: passwordController.text,
                        );
                      }
                    },
                    buttonText: 'reset_password'.tr,
                    height: Dimensions.buttonHeight.h,
                    width: Dimensions.buttonWidth.w,
                    isLoading: authController.isLoading,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
