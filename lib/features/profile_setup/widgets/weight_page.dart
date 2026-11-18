import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/features/profile_setup/controllers/profile_setup_controller.dart';
import 'package:rafeek_app/core/widgets/custom_segmented_control.dart';
import 'package:rafeek_app/features/profile_setup/widgets/weight_scale_widget.dart';
import 'package:rafeek_app/util/dimensions.dart';

class WeightPage extends StatelessWidget {
  const WeightPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        GetBuilder<ProfileSetupController>(
          builder: (controller) {
            return SizedBox(
              width: Dimensions.buttonWidth.w,
              child: CustomSegmentedControl<bool>(
                groupValue: controller.isWeightInLbs,
                labels: const {true: 'LBS', false: 'KG'},
                backgroundColor: theme.shadowColor,
                thumbColor: theme.colorScheme.primary,
                selectedTextColor: Colors.white,
                unselectedTextColor: theme.colorScheme.onSurface,
                onValueChanged: controller.setWeightUnit,
              ),
            );
          },
        ),
        const WeightScaleWidget(),
      ],
    );
  }
}
