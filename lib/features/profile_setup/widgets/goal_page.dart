import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:rafeek_app/core/app_options/controllers/app_options_controller.dart';
import 'package:rafeek_app/features/profile_setup/controllers/profile_setup_controller.dart';
import 'package:rafeek_app/util/dimensions.dart';

class GoalPage extends StatelessWidget {
  const GoalPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProfileSetupController>(
      builder: (controller) {
        return GetBuilder<AppOptionsController>(
          builder: (appOptionsController) {
            if (appOptionsController.isLoading &&
                appOptionsController.goals.isEmpty) {
              return const Center(child: CircularProgressIndicator.adaptive());
            }

            if (appOptionsController.goals.isEmpty) {
              return const SizedBox.shrink();
            }

            return GridView.builder(
              itemCount: appOptionsController.goals.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 5,
                mainAxisSpacing: 5,
              ),
              itemBuilder: (context, index) {
                final goal = appOptionsController.goals[index];
                final isSelected = goal.id == controller.goalKey;

                return GestureDetector(
                  onTap: () => controller.setGoal(goal.id),
                  child: Card(
                    color: Theme.of(
                      context,
                    ).colorScheme.surface.withValues(alpha: 0.95),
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
                          color: isSelected
                              ? Theme.of(context).primaryColor
                              : null,
                        ),
                        SizedBox(height: 12.h),
                        Text(
                          goal.name,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: Dimensions.fontSizeDefault.sp,
                            color: isSelected
                                ? Theme.of(context).primaryColor
                                : null,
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
