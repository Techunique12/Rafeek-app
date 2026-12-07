import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:rafeek_app/core/widgets/custom_text_buttom.dart';
import 'package:rafeek_app/features/profile_setup/controllers/profile_setup_controller.dart';
import 'package:rafeek_app/features/profile_setup/widgets/activity_level_page.dart';
import 'package:rafeek_app/features/profile_setup/widgets/basic_info_page.dart';
import 'package:rafeek_app/features/profile_setup/widgets/basic_info_page_2.dart';
import 'package:rafeek_app/features/profile_setup/widgets/goal_page.dart';
import 'package:rafeek_app/features/profile_setup/widgets/height_page.dart';
import 'package:rafeek_app/features/profile_setup/widgets/weight_page.dart';
import 'package:rafeek_app/util/dimensions.dart';

class ProfileSetupScreen extends StatelessWidget {
  const ProfileSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ProfileSetupController>(
      builder: (controller) {
        return PopScope(
          canPop: controller.isFirstPage,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) {
              controller.previousPage();
            }
          },
          child: Scaffold(
            appBar: AppBar(
              leading: controller.isFirstPage
                  ? null
                  : BackButton(onPressed: controller.previousPage),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'profile_title_${controller.currentPage}'.tr,
                    style: TextStyle(
                      fontSize: Dimensions.fontSizeDefault.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'profile_description_${controller.currentPage}'.tr,
                    style: TextStyle(
                      fontSize: Dimensions.fontSizeExtraSmall.sp,
                    ),
                  ),
                ],
              ),
              actions: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: Dimensions.paddingSizeDefault.w,
                    vertical: 8.h,
                  ),
                  margin: EdgeInsets.symmetric(
                    horizontal: Dimensions.paddingSizeDefault.w,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(
                      context,
                    ).primaryColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    '${controller.currentPage + 1} ${'from'.tr} ${controller.pageCount}',
                    style: TextStyle(
                      fontSize: Dimensions.fontSizeSmall.sp,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                ),
              ],
            ),
            floatingActionButtonLocation:
                FloatingActionButtonLocation.centerFloat,
            floatingActionButton: CustomButtonWidget(
              onPressed: controller.nextPage,
              buttonText: 'next'.tr,
              icon: Icons.arrow_forward,
              padding: EdgeInsets.symmetric(vertical: 12.h),
              width: Dimensions.buttonWidth.w,
            ),
            body: Padding(
              padding: controller.isLastPage
                  ? EdgeInsets.zero
                  : const EdgeInsets.all(Dimensions.paddingSizeDefault),
              child: PageView(
                controller: controller.pageController,
                onPageChanged: controller.onPageChanged,
                physics: const NeverScrollableScrollPhysics(),
                children: const [
                  BasicInfoPage(),
                  WeightPage(),
                  HeightPage(),
                  BasicInfoPage2(),
                  GoalPage(),
                  ActivityLevelPage(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
