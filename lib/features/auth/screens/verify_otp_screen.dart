import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:otp_animated_fields/otp_animated_fields.dart';

import 'package:rafeek_app/core/widgets/custom_text_buttom.dart';
import 'package:rafeek_app/core/widgets/custom_validator_widget.dart';
import 'package:rafeek_app/features/auth/controllers/auth_controller.dart';
import 'package:rafeek_app/util/dimensions.dart';

class VerifyOtpScreen extends StatefulWidget {
  const VerifyOtpScreen({super.key});

  @override
  State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {
  bool isInvalid = false;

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
          return GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => FocusScope.of(context).unfocus(),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 40.w,
                vertical: Dimensions.paddingSizeDefault.h,
              ),
              child: Column(
                children: [
                  Text(
                    'otp_enter_code_description'.tr,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: Dimensions.fontSizeSmall.sp),
                  ),

                  OtpAnimatedField(
                    length: 5,
                    autofocus: true,

                    onCompleted: (_) {
                      if (isInvalid) {
                        setState(() {
                          isInvalid = false;
                        });
                      }
                    },

                    onFailed: (_) {
                      setState(() {
                        isInvalid = true;
                      });
                    },

                    onVerify: (code) async {
                      setState(() {
                        isInvalid = false;
                      });

                      final phoneNumber = Get.arguments as String;

                      final success = await authController.verifyOtp(
                        phoneNumber: phoneNumber,
                        otp: code,
                      );

                      if (!success && mounted) {
                        setState(() {
                          isInvalid = true;
                        });
                      }

                      return success;
                    },

                    onVerified: (_) {
                      if (mounted) {
                        setState(() {
                          isInvalid = false;
                        });
                      }
                    },
                  ),

                  if (isInvalid)
                    CustomValidatorWidget(message: 'otp_invalid'.tr),

                  const Spacer(),

                  Column(
                    children: [
                      Text(
                        'otp_did_not_receive'.tr,
                        style: TextStyle(
                          fontSize: Dimensions.fontSizeSmall.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      if (!authController.canResendOtp)
                        Text(
                          '${'otp_resend_after'.tr} ${authController.formattedOtpTime}',
                          style: TextStyle(
                            fontSize: Dimensions.fontSizeSmall.sp,
                            color: Theme.of(context).hintColor,
                          ),
                        )
                      else
                        CustomButtonWidget(
                          onPressed: () async {
                            setState(() {
                              isInvalid = false;
                            });

                            final phoneNumber = Get.arguments as String;

                            await authController.resendOtp(
                              phoneNumber: phoneNumber,
                            );
                          },
                          buttonText: 'otp_resend_code'.tr,
                          textColor: Theme.of(context).primaryColor,
                          fontSize: Dimensions.fontSizeSmall.sp,
                          transparent: true,
                          isLoading: authController.isResendingOtp,
                        ),
                    ],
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
