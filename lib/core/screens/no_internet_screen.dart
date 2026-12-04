import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/core/widgets/custom_text_buttom.dart';
import 'package:rafeek_app/helper/route_helper.dart';
import 'package:rafeek_app/util/dimensions.dart';
import 'package:rafeek_app/util/images.dart';

class NoInternetScreen extends StatelessWidget {
  const NoInternetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          SizedBox(height: 60.h),
          Center(
            child: Image.asset(
              Get.isDarkMode ? Images.splashDarkLogo : Images.splashLightLogo,
              height: 73.h,
              width: 86.w,
            ),
          ),
          SizedBox(height: 80.h),
          Image.asset(Images.noInternet, width: 170.w),
          SizedBox(height: 25.h),
          Text(
            'no_internet_connection'.tr,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: Dimensions.fontSizeExtraLarge.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(45.w, 10.h, 45.w, 15.h),
            child: Text(
              'check_internet_connection'.tr,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Theme.of(context).colorScheme.outlineVariant,
                fontSize: Dimensions.fontSizeMedium.sp,
              ),
            ),
          ),
          CustomButtonWidget(
            onPressed: () => Get.offAllNamed(RouteHelper.authCheck),
            buttonText: 'retry'.tr,
            transparent: true,
            textColor: Theme.of(context).primaryColor,
          ),
        ],
      ),
    );
  }
}
