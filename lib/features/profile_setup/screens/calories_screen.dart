import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/core/widgets/custom_text_buttom.dart';
import 'package:rafeek_app/features/profile_setup/controllers/profile_setup_controller.dart';
import 'package:rafeek_app/helper/route_helper.dart';
import 'package:rafeek_app/util/dimensions.dart';
import 'package:rafeek_app/util/images.dart';

class CaloriesScreen extends GetView<ProfileSetupController> {
  const CaloriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;
    final calories = (Get.arguments as num?)?.toInt() ?? 0;

    return Scaffold(
      body: Container(
        width: Get.width,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(Images.caloriesScreenBackground),
            fit: BoxFit.cover,
          ),
        ),
        child: Column(
          children: [
            SizedBox(height: 200.h),
            Text(
              'profile_estimated_daily_calories'.tr,
              style: TextStyle(
                color: Colors.white,
                fontSize: Dimensions.paddingSizeExtremeLarge.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            Container(
              height: 180.h,
              width: 285.w,
              margin: EdgeInsets.only(bottom: 15.h, top: 45.h),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(48.r),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$calories',
                    style: TextStyle(
                      color: primaryColor,
                      fontSize: 80.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Image.asset(Images.caloriesImage, width: 54.w),
                ],
              ),
            ),
            Text(
              'profile_calories_per_day'.tr,
              style: TextStyle(
                color: Colors.white,
                fontSize: Dimensions.fontSizeLarge.sp,
              ),
            ),
            SizedBox(height: 35.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'profile_start_your_goal_journey'.tr,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: Dimensions.fontSizeDefault.sp,
                  ),
                ),

                SizedBox(width: 8.w),
                Image.asset(Images.beatIcon, width: 20.w),
              ],
            ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: CustomButtonWidget(
        onPressed: () => Get.offAllNamed(RouteHelper.initial),
        buttonText: 'start_now'.tr,
        icon: Icons.arrow_back,
        height: Dimensions.buttonHeight.h,
        width: Dimensions.buttonWidth.w,
        color: Colors.white,
        textColor: primaryColor,
        iconColor: primaryColor,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
