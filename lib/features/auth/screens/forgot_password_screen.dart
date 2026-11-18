import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:phone_form_field/phone_form_field.dart';

import 'package:rafeek_app/core/widgets/custom_phone_field.dart';
import 'package:rafeek_app/core/widgets/custom_text_buttom.dart';
import 'package:rafeek_app/features/auth/controllers/auth_controller.dart';
import 'package:rafeek_app/util/dimensions.dart';
import 'package:rafeek_app/util/images.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final PhoneController _phoneController = PhoneController(
    initialValue: const PhoneNumber(isoCode: IsoCode.EG, nsn: ''),
  );

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'otp_verification'.tr,
          style: TextStyle(
            fontSize: Dimensions.fontSizeLarge.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: GetBuilder<AuthController>(
        builder: (authController) {
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              vertical: Dimensions.paddingSizeDefault.h,
              horizontal: Dimensions.paddingSizeDefault.w,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Image.asset(Images.lockIcon, width: 375.w, height: 338.h),
                  Text(
                    'otp_verification_title'.tr,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: Dimensions.fontSizeLarge.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    'otp_sms_description'.tr,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: Dimensions.fontSizeSmall.sp),
                  ),
                  SizedBox(height: 30.h),
                  CustomPhoneField(
                    phoneController: _phoneController,
                    textInputAction: TextInputAction.done,
                    required: true,
                    initialCountryCode: 'EG',
                    onSubmitted: (_) => _continue(authController),
                  ),
                  CustomButtonWidget(
                    onPressed: () => _continue(authController),
                    buttonText: 'next'.tr,
                    icon: Icons.arrow_forward,
                    height: Dimensions.buttonHeight.h,
                    width: Dimensions.buttonWidth.w,
                    isLoading: authController.isLoading,
                    margin: EdgeInsets.symmetric(
                      vertical: Dimensions.paddingSizeLarge.h,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _continue(AuthController authController) async {
    FocusScope.of(context).unfocus();

    final isFormValid = _formKey.currentState!.validate();

    if (!isFormValid) return;

    final phone = _phoneController.value.international;

    if (phone.isEmpty) return;

    debugPrint('Forgot Password Phone: $phone');

    await authController.forgotPassword(phoneNumber: phone);
  }
}
