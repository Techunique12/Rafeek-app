import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:rafeek_app/core/widgets/custom_sheet_handle.dart';
import 'package:rafeek_app/core/widgets/custom_text_buttom.dart';
import 'package:rafeek_app/core/widgets/custom_text_field.dart';
import 'package:rafeek_app/features/auth/controllers/auth_controller.dart';
import 'package:rafeek_app/helper/validate_check.dart';
import 'package:rafeek_app/util/dimensions.dart';

class DeleteAcountWidget extends StatefulWidget {
  const DeleteAcountWidget({super.key});

  @override
  State<DeleteAcountWidget> createState() => _DeleteAcountWidgetState();
}

class _DeleteAcountWidgetState extends State<DeleteAcountWidget> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AuthController>(
      builder: (authController) {
        final colorScheme = Theme.of(context).colorScheme;
        final isLoading = authController.isLoading;

        return IgnorePointer(
          ignoring: isLoading,
          child: Padding(
            padding: EdgeInsets.only(
              left: Dimensions.paddingSizeDefault.w,
              right: Dimensions.paddingSizeDefault.w,
              top: 8.h,
              bottom: MediaQuery.of(context).viewInsets.bottom + 16.h,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(child: CustomSheetHandle()),

                  SizedBox(height: 12.h),

                  Text(
                    'confirm_password'.tr,
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontSize: Dimensions.fontSizeLarge.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  SizedBox(height: 10.h),

                  Text(
                    'enter_password_to_delete_account'.tr,
                    style: TextStyle(
                      color: colorScheme.onSurfaceVariant,
                      fontSize: Dimensions.fontSizeSmall.sp,
                    ),
                  ),

                  SizedBox(height: 16.h),

                  CustomTextField(
                    controller: _passwordController,
                    hint: 'password'.tr,
                    required: true,
                    keyboardType: TextInputType.visiblePassword,
                    textInputAction: TextInputAction.done,
                    obscureText: true,
                    prefixIcon: Icons.lock_outline,
                    validator: ValidateCheck.validatePassword,
                  ),

                  SizedBox(height: 20.h),

                  Row(
                    children: [
                      Expanded(
                        child: CustomButtonWidget(
                          onPressed: () async {
                            if (!(_formKey.currentState?.validate() ?? false)) {
                              return;
                            }

                            await authController.deleteAccount(
                              password: _passwordController.text,
                            );
                          },
                          buttonText: 'confirm_deletion'.tr,
                          isLoading: isLoading,
                        ),
                      ),

                      SizedBox(width: 10.w),

                      Expanded(
                        child: CustomButtonWidget(
                          onPressed: () => Get.back(),
                          buttonText: 'cancel'.tr,
                          transparent: true,
                          isBorder: true,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 16.h),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
