import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:rafeek_app/core/extension/date_time_extinsion.dart';
import 'package:rafeek_app/core/widgets/custom_dropdown_field.dart';

import 'package:rafeek_app/core/widgets/custom_snackbar_widget.dart';
import 'package:rafeek_app/core/widgets/custom_text_buttom.dart';

import 'package:rafeek_app/features/dashboard/controllers/dashboard_controller.dart';
import 'package:rafeek_app/features/injection/controllers/injection_controller.dart';
import 'package:rafeek_app/features/injection/widgets/injection_settings_widget.dart';

import 'package:rafeek_app/util/app_colors.dart';
import 'package:rafeek_app/util/dimensions.dart';

class InjectionScreen extends StatefulWidget {
  const InjectionScreen({super.key});

  @override
  State<InjectionScreen> createState() => _InjectionScreenState();
}

class _InjectionScreenState extends State<InjectionScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final controller = Get.find<InjectionController>();

      if (!controller.hasLoadedHistory) {
        controller.getInjectionHistory();
      }

      if (controller.injectionSettings == null) {
        controller.getInjectionSettings();
      }
    });
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final controller = Get.find<InjectionController>();

    if (controller.injectionSettings?.enabled != true) return;
    if (!controller.hasLoadedHistory) return;

    if (_scrollController.position.extentAfter < 200) {
      controller.loadMoreInjectionHistory();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'active_reatment'.tr,
          style: TextStyle(
            fontSize: Dimensions.fontSizeLarge.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              _showInjectionSettingsSheet(Get.find<InjectionController>());
            },
            icon: Icon(Icons.settings_outlined, size: 24.sp),
            tooltip: 'injection_settings'.tr,
          ),
          SizedBox(width: 5.w),
        ],
      ),
      body: GetBuilder<InjectionController>(
        builder: (injectionController) {
          return RefreshIndicator.adaptive(
            onRefresh: () async {
              await Future.wait([
                injectionController.getInjectionSettings(),
                injectionController.getInjectionHistory(),
              ]);
            },
            child: CustomScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Dimensions.paddingSizeDefault,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 15.h),
                        _buildAchievement(colorScheme),
                        SizedBox(height: 15.h),
                      ],
                    ),
                  ),
                ),

                ..._buildContentSlivers(colorScheme, injectionController),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showInjectionSettingsSheet(InjectionController controller) {
    final settings = controller.injectionSettings;

    if (settings == null) {
      showCustomSnackBar('please_wait'.tr);
      return;
    }

    Get.bottomSheet(
      InjectionSettingsWidget(settings: settings),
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

  Widget _buildAchievement(ColorScheme colorScheme) {
    return GetBuilder<DashboardController>(
      builder: (dashboardController) {
        return Column(
          children: [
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
                backgroundColor: const Color(0xff0D3E2A),
              ),
            ),
          ],
        );
      },
    );
  }

  List<Widget> _buildContentSlivers(
    ColorScheme colorScheme,
    InjectionController controller,
  ) {
    // Settings loading
    if (controller.injectionSettings == null) {
      return [_buildLoadingSliver()];
    }

    // Initial history loading
    if (controller.isLoading && !controller.hasLoadedHistory) {
      return [_buildLoadingSliver()];
    }

    // History loading error
    if (!controller.hasLoadedHistory) {
      return [_buildErrorSliver(colorScheme)];
    }

    final hasHistory = controller.history.isNotEmpty;

    return [
      // Injection status and history title
      _buildInjectionContentSliver(colorScheme, controller),

      // Show history only when available
      if (hasHistory) _buildHistorySliver(colorScheme, controller),
    ];
  }

  SliverFillRemaining _buildLoadingSliver() {
    return const SliverFillRemaining(
      hasScrollBody: false,
      child: Center(child: CircularProgressIndicator.adaptive()),
    );
  }

  SliverFillRemaining _buildErrorSliver(ColorScheme colorScheme) {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: _buildLoadError(colorScheme),
    );
  }

  SliverPadding _buildInjectionContentSliver(
    ColorScheme colorScheme,
    InjectionController controller,
  ) {
    final settings = controller.injectionSettings!;
    final hasHistory = controller.history.isNotEmpty;

    return SliverPadding(
      padding: const EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSizeDefault,
      ),
      sliver: SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInjectionStatus(
              colorScheme,
              controller,
              isEnabled: settings.enabled,
            ),

            // History title only when history exists
            if (hasHistory) ...[
              SizedBox(height: 20.h),
              Text(
                'dose_date'.tr,
                style: TextStyle(
                  fontSize: Dimensions.fontSizeDefault.sp,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurface,
                ),
              ),
              SizedBox(height: 5.h),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInjectionStatus(
    ColorScheme colorScheme,
    InjectionController controller, {
    required bool isEnabled,
  }) {
    if (!isEnabled) {
      return _buildInjectionDisabled(colorScheme);
    }

    if (controller.injectionTakenToday) {
      return _buildAlreadyTakenMessage(colorScheme, controller);
    }

    return _buildDailyDose(colorScheme, controller);
  }

  Widget _buildInjectionDisabled(ColorScheme colorScheme) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 16.h),
      child: Row(
        children: [
          Icon(
            Icons.info_outline,
            color: colorScheme.onSurfaceVariant,
            size: 24.sp,
          ),

          SizedBox(width: 10.w),

          Expanded(
            child: Text(
              'injection_disabled_description'.tr,
              style: TextStyle(
                color: colorScheme.onSurface,
                fontSize: Dimensions.fontSizeSmall.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadError(ColorScheme colorScheme) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, size: 40.sp),

          SizedBox(height: 12.h),

          Text(
            'injection_history_load_error'.tr,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: Dimensions.fontSizeDefault.sp,
              color: colorScheme.onSurface,
            ),
          ),

          SizedBox(height: 12.h),

          CustomButtonWidget(
            onPressed: () async {
              final controller = Get.find<InjectionController>();

              await Future.wait([
                controller.getInjectionSettings(),
                controller.getInjectionHistory(),
              ]);
            },
            buttonText: 'retry'.tr,
            transparent: true,
            textColor: colorScheme.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildAlreadyTakenMessage(
    ColorScheme colorScheme,
    InjectionController controller,
  ) {
    final status = controller.injection?.status;
    final injection = controller.todayInjection;

    final takenAt = injection?.takenAt ?? status?.lastTakenAt;
    final dose = injection?.dose ?? status?.lastDose;

    final doseText = dose?.toString() ?? '-';
    final unit = controller.injectionSettings?.injection?.unit ?? 'mg';

    final date = takenAt?.formatDoseDate ?? '-';
    final time = takenAt?.formatDoseTime ?? '-';
    final nextDate = status?.nextDoseDate?.formatDoseDate;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.check_circle_outline,
                color: Colors.green,
                size: 20.sp,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  'injection_token'.trParams({
                    'dose': '$doseText $unit',
                    'date': date,
                    'time': time,
                  }),
                  style: TextStyle(
                    color: colorScheme.onSurface,
                    fontSize: Dimensions.fontSizeSmall.sp,
                  ),
                ),
              ),
            ],
          ),
          if (nextDate != null) ...[
            SizedBox(height: 8.h),
            Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  color: colorScheme.primary,
                  size: 18.sp,
                ),
                SizedBox(width: 8.w),
                Text(
                  'next_injection_date'.trParams({'date': nextDate}),
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontSize: Dimensions.fontSizeSmall.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDailyDose(
    ColorScheme colorScheme,
    InjectionController controller,
  ) {
    final injection = controller.injectionSettings?.injection;
    final isWeekly = injection?.frequency == 'weekly';
    return Container(
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: Dimensions.radiusLarge.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Column(
        children: [
          CustomDropdownFormField<double>(
            items: (controller.injectionSettings?.injection?.doses ?? []).map((
              dose,
            ) {
              return DropdownMenuItem<double>(
                value: dose,
                child: Text(
                  '$dose ${controller.injectionSettings?.injection?.unit ?? 'mg'}',
                  style: TextStyle(fontSize: Dimensions.fontSizeSmall.sp),
                ),
              );
            }).toList(),
            label: isWeekly ? 'weekly_dose'.tr : 'daily_dose'.tr,
            hint: '0.0',
            initialValue: double.tryParse(controller.doseController.text),
            onChanged: (value) {
              controller.doseController.text = value?.toString() ?? '';
            },
          ),
          CustomButtonWidget(
            onPressed: controller.canSaveDose
                ? () => _saveDose(controller)
                : null,
            buttonText: 'save_dose'.tr,
            height: Dimensions.buttonHeight.h,
            width: Dimensions.buttonWidth.w,
            margin: EdgeInsets.only(top: 10.h),
            radius: Dimensions.radiusLarge.r,
            isLoading: controller.isLoadingSave,
          ),
        ],
      ),
    );
  }

  Future<void> _saveDose(InjectionController controller) async {
    final dose = double.tryParse(controller.doseController.text.trim());

    if (dose == null || !dose.isFinite || dose <= 0) {
      showCustomSnackBar('please_enter_valid_dose'.tr);
      return;
    }

    await controller.saveDose(dose: dose);
  }

  Widget _buildHistorySliver(
    ColorScheme colorScheme,
    InjectionController controller,
  ) {
    final groups = controller.groupedHistory;

    if (groups.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    return SliverPadding(
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSizeDefault,
        vertical: 5.h,
      ),
      sliver: SliverList(
        delegate: SliverChildListDelegate([
          ...groups.entries.map((entry) {
            final records = entry.value;

            final groupName = controller.getInjectionGroupName(records.first);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Injection name
                Padding(
                  padding: EdgeInsets.only(top: 10.h, bottom: 8.h),
                  child: Text(
                    groupName,
                    style: TextStyle(
                      fontSize: Dimensions.fontSizeDefault.sp,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),

                // Same original dose item design
                ...records.map((injection) {
                  return Padding(
                    padding: EdgeInsets.only(bottom: 10.h),
                    child: _buildDoseItem(
                      colorScheme,
                      date: injection.takenAt?.formatDoseDate ?? '-',
                      amount: injection.dose.toString(),
                    ),
                  );
                }),
              ],
            );
          }),

          // Pagination loader
          if (controller.isLoadingMore)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 12.h),
              child: const Center(child: CircularProgressIndicator.adaptive()),
            ),
        ]),
      ),
    );
  }

  Widget _buildDoseItem(
    ColorScheme colorScheme, {
    required String date,
    required String amount,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSizeDefault,
        vertical: Dimensions.paddingSizeSmall,
      ),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(Dimensions.radiusLarge.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8.r,
            offset: Offset(0, 2.h),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            Icons.medication_outlined,
            size: 22.sp,
            color: colorScheme.primary,
          ),

          SizedBox(width: 12.w),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  date,
                  style: TextStyle(
                    fontSize: Dimensions.fontSizeSmall.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                SizedBox(height: 3.h),

                Text(
                  '$amount ml',
                  style: TextStyle(
                    fontSize: Dimensions.fontSizeExtraSmall.sp,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
