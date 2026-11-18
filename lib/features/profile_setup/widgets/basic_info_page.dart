import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/core/enums/gender_enum.dart';
import 'package:rafeek_app/core/widgets/custom_text_field.dart';
import 'package:rafeek_app/features/profile_setup/controllers/profile_setup_controller.dart';
import 'package:rafeek_app/util/dimensions.dart';

class BasicInfoPage extends StatelessWidget {
  const BasicInfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProfileSetupController>(
      builder: (controller) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomTextField(
              label: 'age'.tr,
              hint: 'enter_your_age'.tr,
              keyboardType: TextInputType.number,
              controller: controller.ageController,
              required: true,
            ),

            SizedBox(height: 25.h),

            Text(
              'gender'.tr,
              style: TextStyle(fontSize: Dimensions.fontSizeSmall.sp),
            ),

            _buildGenderWidget(controller),
          ],
        );
      },
    );
  }

  Widget _buildGenderWidget(ProfileSetupController controller) {
    return RadioGroup<Gender>(
      groupValue: controller.gender,
      onChanged: (value) {
        if (value != null) {
          controller.setGender(value);
        }
      },
      child: Row(
        children: [
          Expanded(
            child: RadioListTile<Gender>(
              value: Gender.male,
              title: Text('male'.tr),
              contentPadding: EdgeInsets.zero,
            ),
          ),
          Expanded(
            child: RadioListTile<Gender>(
              value: Gender.female,
              title: Text('female'.tr),
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }
}
