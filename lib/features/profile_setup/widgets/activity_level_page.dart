import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/core/app_options/controllers/app_options_controller.dart';
import 'package:rafeek_app/features/profile_setup/controllers/profile_setup_controller.dart';
import 'package:rafeek_app/util/dimensions.dart';

class ActivityLevelPage extends StatelessWidget {
  const ActivityLevelPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProfileSetupController>(
      builder: (controller) {
        return RadioGroup<String>(
          groupValue: controller.activityLevel,
          onChanged: (value) {
            if (value != null) {
              controller.setActivityLevel(value);
            }
          },
          child: GetBuilder<AppOptionsController>(
            builder: (appOptions) {
              return Column(
                children: appOptions.activityLevels
                    .map(
                      (activityLevel) => _buildRadioListTile(
                        value: activityLevel.key,
                        title: activityLevel.label,
                      ),
                    )
                    .toList(),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildRadioListTile({required String value, required String title}) {
    return RadioListTile<String>(
      value: value,
      title: Text(
        title,
        style: TextStyle(fontSize: Dimensions.fontSizeDefault.sp),
      ),
    );
  }
}
