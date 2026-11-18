import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:rafeek_app/core/extension/date_time_extinsion.dart';
import 'package:rafeek_app/core/widgets/custom_snackbar_widget.dart';
import 'package:rafeek_app/core/widgets/custom_text_buttom.dart';
import 'package:rafeek_app/core/widgets/premium_gate.dart';
import 'package:rafeek_app/features/auth/controllers/auth_controller.dart';
import 'package:rafeek_app/features/dashboard/controllers/dashboard_controller.dart';
import 'package:rafeek_app/features/dashboard/widgets/calories_card_widget.dart';
import 'package:rafeek_app/features/dashboard/widgets/loading_widget.dart';
import 'package:rafeek_app/features/injection/controllers/injection_controller.dart';
import 'package:rafeek_app/features/navigation/controllers/navigation_controller.dart';
import 'package:rafeek_app/features/notification/widgets/notification_button.dart';
import 'package:rafeek_app/features/dashboard/widgets/system_plan_widget.dart';
import 'package:rafeek_app/features/sos/bindings/sos_binding.dart';
import 'package:rafeek_app/features/sos/controllers/sos_controller.dart';
import 'package:rafeek_app/features/sos/widgets/sos_bottom_sheet.dart';
import 'package:rafeek_app/features/subscription/screens/subscription_required_screen.dart';
import 'package:rafeek_app/helper/route_helper.dart';
import 'package:rafeek_app/util/app_colors.dart';
import 'package:rafeek_app/util/dimensions.dart';
import 'package:rafeek_app/util/images.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GetBuilder<DashboardController>(
      builder: (dashboardController) {
        return RefreshIndicator.adaptive(
          onRefresh: () {
            return dashboardController.getDashboardSummary();
          },
          child: Scaffold(
            floatingActionButtonLocation:
                FloatingActionButtonLocation.startFloat,

            floatingActionButton: !dashboardController.isLoading
                ? PremiumGate(
                    child: Padding(
                      padding: EdgeInsets.only(right: 10.w),
                      child: IconButton.outlined(
                        onPressed: showSosBottomSheet,
                        style: IconButton.styleFrom(
                          backgroundColor: colorScheme.primary,
                          side: BorderSide.none,
                          padding: EdgeInsets.all(
                            Dimensions.paddingSizeSmall.sp,
                          ),
                        ),
                        icon: Icon(
                          Icons.emergency_rounded,
                          color: Colors.white,
                          size: Dimensions.iconSizeExtraLarge.sp,
                        ),
                      ),
                    ),
                  )
                : null,

            body:
                dashboardController.isLoading &&
                    dashboardController.summary == null
                ? LoadingWidget()
                : ListView(
                    padding: EdgeInsets.all(
                      Dimensions.paddingSizeExtraLarge.w,
                    ).copyWith(top: 0, bottom: 65.h),
                    children: [
                      _buildWelcomeWidget(dashboardController),
                      SizedBox(height: 12.h),

                      Text(
                        'calories'.tr,
                        style: TextStyle(
                          color: colorScheme.onSurface,
                          fontSize: Dimensions.fontSizeDefault.sp,
                        ),
                      ),
                      SizedBox(height: 12.h),

                      const CaloriesCardWidget(),
                      SizedBox(height: 15.h),

                      SystemPlanWidget(),
                      SizedBox(height: 15.h),

                      _buildActionButtons(),
                      SizedBox(height: 15.h),

                      _buildWaterCard(dashboardController),
                      SizedBox(height: 15.h),

                      if (dashboardController.usesWeightLossInjections) ...[
                        _buildInjectionCard(dashboardController),
                        SizedBox(height: 15.h),
                      ],
                    ],
                  ),
          ),
        );
      },
    );
  }

  Widget _buildWelcomeWidget(DashboardController dashboardController) {
    final colorScheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: Container(
        height: 68.h,
        width: double.infinity,
        decoration: BoxDecoration(
          color: colorScheme.primary,
          borderRadius: BorderRadius.circular(32.r),
        ),
        alignment: Alignment.center,
        child: ListTile(
          contentPadding: EdgeInsets.symmetric(horizontal: 8.w),
          leading: CircleAvatar(
            radius: 24.w,
            backgroundColor: const Color(0xff2B201C),
            child: Image.asset(Images.personIcon, fit: BoxFit.contain),
          ),
          title: Text(
            'welcome_user'.trParams({'name': dashboardController.userName}),
            style: TextStyle(
              color: Colors.white,
              fontSize: Dimensions.fontSizeExtraSmall.sp,
            ),
          ),
          subtitle: Text(
            DateTime.now().formatDate,
            style: TextStyle(
              color: colorScheme.onPrimary.withValues(alpha: 0.7),
              fontSize: Dimensions.fontSizeExtraSmall.sp,
            ),
          ),
          trailing: NotificationButton(),
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    final colorScheme = Theme.of(context).colorScheme;

    return GetBuilder<NavigationController>(
      builder: (navigationController) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildActionButton(
              title: 'middle_solution'.tr,
              image: Images.middleSolution,
              backgroundColor: colorScheme.primary,
              textColor: Colors.white,
              onPressed: () {
                final authController = Get.find<AuthController>();

                if (authController.isPremium) {
                  Get.toNamed(RouteHelper.letsTalk);
                } else {
                  showPremiumRequiredSheet();
                }
              },
            ),
            _buildActionButton(
              title: 'smart_companion'.tr,
              image: Images.smartCompanion,
              backgroundColor: colorScheme.surfaceContainer,
              textColor: colorScheme.onSurface,
              onPressed: () {
                navigationController.changeTabIndex(2);
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildActionButton({
    required String title,
    required String image,
    required Color backgroundColor,
    required Color textColor,
    required VoidCallback onPressed,
  }) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    final textWidget = Text(
      title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: textColor,
        fontSize: Dimensions.fontSizeDefault.sp,
      ),
    );

    final imageWidget = Image.asset(
      image,
      width: 47.w,
      height: 44.h,
      fit: BoxFit.contain,
    );

    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.all(12.w),
        backgroundColor: backgroundColor,
        foregroundColor: textColor,
        shadowColor: Theme.of(context).colorScheme.onSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge.r),
        ),
        fixedSize: Size(152.w, 127.h),
        alignment: AlignmentDirectional.centerStart,
      ),
      child: isLandscape
          ? Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [textWidget, imageWidget],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [textWidget, imageWidget],
            ),
    );
  }

  Widget _buildWaterCard(DashboardController dashboardController) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final waterInactiveColor = theme.brightness == Brightness.dark
        ? const Color(0xff1E3A5F)
        : AppColors.waterBackground;

    final waterGoal = dashboardController.waterGoal;
    final waterCups = dashboardController.waterCups;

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
            leading: Icon(
              Icons.water_drop_outlined,
              color: AppColors.waterColor,
              size: 24.sp,
            ),
            title: Text(
              'water'.tr,
              style: TextStyle(
                color: colorScheme.onSurface,
                fontSize: Dimensions.fontSizeDefault.sp,
              ),
            ),
            trailing: Text(
              'water_cups'.trParams({
                'current': waterCups.toString(),
                'total': waterGoal.toString(),
              }),
              style: TextStyle(
                color: AppColors.waterColor,
                fontSize: Dimensions.fontSizeSmall.sp,
              ),
            ),
          ),
          SizedBox(
            height: 33.h,
            child: ListView.builder(
              itemCount: waterGoal.clamp(0, 30),
              scrollDirection: Axis.horizontal,
              itemBuilder: (context, index) {
                final isFilled = index < waterCups;

                return InkWell(
                  borderRadius: BorderRadius.circular(50.r),
                  onTap: dashboardController.isUpdatingWater
                      ? null
                      : () {
                          if (!isFilled) {
                            dashboardController.updateWaterIntake(
                              cups: index + 1,
                            );
                          }
                        },
                  child: Container(
                    width: 32.w,
                    margin: EdgeInsetsDirectional.only(start: 5.w),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isFilled
                          ? AppColors.waterColor
                          : waterInactiveColor,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInjectionCard(DashboardController dashboardController) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final injectionTakenToday = dashboardController.injectionTakenToday;

    return Container(
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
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
            dense: true,
            leading: Icon(
              Icons.vaccines_outlined,
              color: AppColors.injectionColor,
              size: 24.sp,
            ),
            title: Text(
              'weight_loss_injections'.tr,
              style: TextStyle(
                color: colorScheme.onSurface,
                fontSize: Dimensions.fontSizeDefault.sp,
              ),
            ),
            trailing: !injectionTakenToday
                ? GetBuilder<InjectionController>(
                    builder: (injectionController) {
                      return CustomButtonWidget(
                        onPressed: () async {
                          final dose = dashboardController.lastDose ?? 0;

                          if (dose <= 0) {
                            showCustomSnackBar('no_dose_recorded'.tr);
                            return;
                          }

                          await injectionController.saveDose(dose: dose);
                        },
                        buttonText: 'injection_taken'.tr,
                        icon: Icons.done,
                        fontSize: Dimensions.fontSizeExtraSmall.sp,
                        isLoading: injectionController.isLoadingSave,
                      );
                    },
                  )
                : null,
          ),
          if (injectionTakenToday)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
              decoration: BoxDecoration(
                color: AppColors.injectionColor.withValues(
                  alpha: theme.brightness == Brightness.dark ? 0.15 : 0.08,
                ),
                borderRadius: BorderRadius.circular(Dimensions.radiusDefault.r),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      'injection_taken'.tr,
                      style: TextStyle(
                        color: colorScheme.onSurface,
                        fontSize: Dimensions.fontSizeDefault.sp,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Flexible(
                    child: Text(
                      dashboardController.lastTakenAt?.formatDoseDate ?? '',
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        color: colorScheme.onSurfaceVariant,
                        fontSize: Dimensions.fontSizeDefault.sp,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  void showSosBottomSheet() {
    if (!Get.isRegistered<SosController>()) {
      SosBinding().dependencies();
    }

    final controller = Get.find<SosController>();

    Get.bottomSheet(
      const SosBottomSheet(),
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(Dimensions.radiusDefault.r),
        ),
      ),
      enableDrag: true,
    );

    controller.open();
  }

  void showPremiumRequiredSheet() {
    Get.bottomSheet(
      const SubscriptionRequiredScreen(showDragHeader: true),
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(Dimensions.radiusDefault.r),
        ),
      ),
      enableDrag: true,
    );
  }
}
