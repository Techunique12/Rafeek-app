import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/features/dashboard/controllers/dashboard_controller.dart';
import 'package:rafeek_app/helper/route_helper.dart';
import 'package:rafeek_app/util/app_colors.dart';
import 'package:rafeek_app/util/dimensions.dart';
import 'package:rafeek_app/util/images.dart';

class SystemPlanWidget extends StatelessWidget {
  const SystemPlanWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return GetBuilder<DashboardController>(
      builder: (dashboardController) {
        return Container(
          padding: const EdgeInsets.all(
            Dimensions.paddingSizeDefault,
          ).copyWith(top: 0),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainer,
            borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge.r),
            boxShadow: [
              BoxShadow(
                color: colorScheme.onSurface.withValues(alpha: 0.12),
                blurRadius: 12.r,
                offset: Offset(0, 4.h),
              ),
            ],
          ),
          child: Column(
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                minLeadingWidth: 13.w,
                horizontalTitleGap: 6.w,

                leading: Image.asset(Images.caloriesImage, width: 13.w),

                title: Text(
                  'your_plan'.trParams({
                    'plan': dashboardController.systemTypeLabel,
                  }),
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: Dimensions.fontSizeDefault.sp,
                  ),
                ),

                trailing: TextButton(
                  onPressed: () => Get.toNamed(RouteHelper.system),
                  child: Text(
                    'show_more'.tr,
                    style: TextStyle(fontSize: Dimensions.fontSizeSmall.sp),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'achievement_percentage'.tr,
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontSize: Dimensions.fontSizeExtraSmall.sp,
                    ),
                  ),

                  Text(
                    '${dashboardController.mealsLogged}/${dashboardController.mealsTotal}',
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontSize: Dimensions.fontSizeExtraSmall.sp,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 10.h),

              ClipRRect(
                borderRadius: BorderRadius.circular(10.r),
                child: LinearProgressIndicator(
                  minHeight: 8.h,
                  value: dashboardController.planPercent,
                  color: AppColors.proteinColor,
                  backgroundColor: Color(0xff0D3E2A),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
