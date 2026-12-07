import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:rafeek_app/core/app_options/controllers/app_options_controller.dart';
import 'package:rafeek_app/core/widgets/custom_text_buttom.dart';

class AppOptionsView extends StatelessWidget {
  final Widget Function(AppOptionsController controller) builder;
  final Widget? loadingWidget;

  const AppOptionsView({super.key, required this.builder, this.loadingWidget});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GetBuilder<AppOptionsController>(
      builder: (controller) {
        if (controller.isLoading && !controller.hasLoaded) {
          return loadingWidget ??
              const Center(child: CircularProgressIndicator.adaptive());
        }

        if (controller.hasError || !controller.hasLoaded) {
          return Center(
            child: Padding(
              padding: EdgeInsets.all(24.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.cloud_off_outlined,
                    size: 55.sp,
                    color: colorScheme.error,
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'failed_to_load_options'.tr,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'check_connection_and_try_again'.tr,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  SizedBox(height: 20.h),
                  CustomButtonWidget(
                    onPressed: () {
                      controller.getOptionsTypes(forceRefresh: true);
                    },
                    isLoading: controller.isLoading,
                    buttonText: 'retry'.tr,
                    transparent: true,
                  ),
                ],
              ),
            ),
          );
        }

        return builder(controller);
      },
    );
  }
}
