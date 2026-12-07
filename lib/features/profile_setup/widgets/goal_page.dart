import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:rafeek_app/core/app_options/widgets/app_options_view.dart';
import 'package:rafeek_app/features/profile_setup/controllers/profile_setup_controller.dart';
import 'package:rafeek_app/util/dimensions.dart';

class GoalPage extends StatelessWidget {
  const GoalPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GetBuilder<ProfileSetupController>(
      builder: (controller) {
        return AppOptionsView(
          builder: (appOptionsController) {
            final goals = appOptionsController.goals;

            return GridView.builder(
              itemCount: goals.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 5,
                mainAxisSpacing: 5,
              ),
              itemBuilder: (context, index) {
                final goal = goals[index];
                final isSelected = goal.id == controller.goalKey;

                return GestureDetector(
                  onTap: () => controller.setGoal(goal.id),
                  child: Card(
                    color: colorScheme.surface.withValues(alpha: 0.95),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        Dimensions.radiusExtraLarge.r,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          goal.icon,
                          color: isSelected ? colorScheme.primary : null,
                        ),
                        SizedBox(height: 12.h),
                        Text(
                          goal.name,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: Dimensions.fontSizeDefault.sp,
                            color: isSelected ? colorScheme.primary : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
