import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/core/widgets/custom_text_buttom.dart';
import 'package:rafeek_app/util/dimensions.dart';

class CustomDialogWidget extends StatelessWidget {
  final String title;
  final String message;
  final String confirmText;
  final VoidCallback? onConfirm;
  final bool isDestructive;

  const CustomDialogWidget({
    super.key,
    required this.title,
    required this.message,
    this.confirmText = 'OK',
    this.onConfirm,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final confirmColor = isDestructive ? Colors.red : colorScheme.primary;

    return AlertDialog.adaptive(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault.r),
      ),
      title: Text(
        title,
        style: TextStyle(fontSize: Dimensions.fontSizeDefault.sp),
      ),
      contentPadding: EdgeInsets.fromLTRB(23.w, 10.h, 23.w, 10.h),
      content: Text(
        message,
        style: TextStyle(fontSize: Dimensions.fontSizeExtraSmall.sp),
      ),
      actionsPadding: EdgeInsets.zero,
      actions: [
        CustomButtonWidget(
          onPressed: () => Get.back(),
          buttonText: 'cancel'.tr,
          fontSize: Dimensions.fontSizeSmall.sp,
          color: colorScheme.primary,
          transparent: true,
        ),
        CustomButtonWidget(
          onPressed: () {
            Get.back();
            onConfirm?.call();
          },
          buttonText: confirmText,
          fontSize: Dimensions.fontSizeSmall.sp,
          transparent: true,
          textColor: confirmColor,
        ),
      ],
    );
  }
}
