import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/features/profile_setup/controllers/profile_setup_controller.dart';
import 'package:rafeek_app/util/dimensions.dart';

class BasicInfoPage2 extends StatelessWidget {
  const BasicInfoPage2({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProfileSetupController>(
      builder: (controller) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'profile_question_weight_loss_diabetes_injections'.tr,
            style: TextStyle(fontSize: Dimensions.fontSizeSmall.sp),
          ),
          SizedBox(height: 25.h),
          RadioGroup<bool>(
            groupValue: controller.usesWeightLossInjections,
            onChanged: (value) {
              if (value != null) {
                controller.setUsesWeightLossInjections(value);
              }
            },
            child: Row(
              children: [
                Expanded(
                  child: RadioListTile<bool>(
                    value: true,
                    title: Text('yes'.tr),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                Expanded(
                  child: RadioListTile<bool>(
                    value: false,
                    title: Text('no'.tr),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
