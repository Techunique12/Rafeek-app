import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:rafeek_app/features/dashboard/controllers/dashboard_controller.dart';
import 'package:rafeek_app/helper/route_helper.dart';
import 'package:rafeek_app/util/dimensions.dart';

class NotificationButton extends StatelessWidget {
  const NotificationButton({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GetBuilder<DashboardController>(
      builder: (dashboardController) {
        final unreadCount = dashboardController.unreadNotifications;

        return IconButton(
          style: IconButton.styleFrom(
            shape: const CircleBorder(side: BorderSide(color: Colors.white)),
          ),
          onPressed: () => Get.toNamed(RouteHelper.notifications),
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(
                Icons.notifications_active_outlined,
                size: Dimensions.iconSizeMedium.sp,
                color: Colors.white,
              ),

              if (unreadCount > 0)
                PositionedDirectional(
                  bottom: -8.h,
                  start: -15.w,
                  child: Container(
                    constraints: BoxConstraints(
                      minWidth: 15.w,
                      minHeight: 15.w,
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: 3.w,
                      vertical: 1.h,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      shape: unreadCount > 9
                          ? BoxShape.rectangle
                          : BoxShape.circle,
                      borderRadius: unreadCount > 9
                          ? BorderRadius.circular(10.r)
                          : null,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      unreadCount > 99 ? '99+' : '$unreadCount',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 9.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
