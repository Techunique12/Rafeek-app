import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/core/extension/date_time_extinsion.dart';
import 'package:rafeek_app/core/widgets/custom_snackbar_widget.dart';

import 'package:rafeek_app/core/widgets/custom_text_buttom.dart';
import 'package:rafeek_app/core/widgets/custom_text_field.dart';
import 'package:rafeek_app/features/dashboard/controllers/dashboard_controller.dart';
import 'package:rafeek_app/features/injection/controllers/injection_controller.dart';
import 'package:rafeek_app/features/injection/domain/models/injection_response_model.dart';
import 'package:rafeek_app/util/app_colors.dart';
import 'package:rafeek_app/util/dimensions.dart';

class InjectionScreen extends StatefulWidget {
  const InjectionScreen({super.key});

  @override
  State<InjectionScreen> createState() => _InjectionScreenState();
}

class _InjectionScreenState extends State<InjectionScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _doseController = TextEditingController();

  bool _doseInitialized = false;

  @override
  void initState() {
    super.initState();

    _scrollController.addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Get.find<InjectionController>().getInjectionHistory();
    });
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final controller = Get.find<InjectionController>();

    if (_scrollController.position.extentAfter < 200) {
      controller.loadMoreInjectionHistory();
    }
  }

  void _initializeDoseIfNeeded(InjectionController controller) {
    if (_doseInitialized || controller.isLoading) return;

    _doseController.text = controller.lastDose.toString();
    _doseInitialized = true;
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _doseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'your_plan'.trParams({'plan': ''}).replaceAll(':', ''),
          style: TextStyle(
            fontSize: Dimensions.fontSizeLarge.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: GetBuilder<DashboardController>(
        builder: (dashboardController) {
          return GetBuilder<InjectionController>(
            builder: (injectionController) {
              _initializeDoseIfNeeded(injectionController);

              final history = injectionController.history;

              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Dimensions.paddingSizeDefault,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 15.h),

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
                          '${dashboardController.mealsLogged}/'
                          '${dashboardController.mealsTotal}',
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

                    SizedBox(height: 15.h),
                    if (!injectionController.injectionTakenToday &&
                        !injectionController.isLoading)
                      _buildDailyDose(colorScheme, injectionController),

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

                    Expanded(
                      child: _buildHistory(
                        colorScheme,
                        injectionController,
                        history,
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildDailyDose(
    ColorScheme colorScheme,
    InjectionController controller,
  ) {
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
          CustomTextField(
            label: 'daily_dose_ml'.tr,
            controller: _doseController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.done,
          ),

          CustomButtonWidget(
            onPressed: () async {
              final dose = double.tryParse(_doseController.text.trim());

              if (dose == null || !dose.isFinite || dose <= 0) {
                showCustomSnackBar('please_enter_valid_dose'.tr);
                return;
              }

              await controller.saveDose(dose: dose);
            },
            buttonText: 'save_dose'.tr,
            height: Dimensions.buttonHeight.h,
            width: Dimensions.buttonWidth.w,
            margin: EdgeInsets.only(top: 10.h),
            radius: Dimensions.radiusExtraLarge.r,
            isLoading: controller.isLoadingSave,
          ),
        ],
      ),
    );
  }

  Widget _buildHistory(
    ColorScheme colorScheme,
    InjectionController controller,
    List<InjectionRecordModel> history,
  ) {
    if (controller.isLoading) {
      return const Center(child: CircularProgressIndicator.adaptive());
    }

    if (history.isEmpty) {
      return Center(
        child: Text(
          'no_results_found'.tr,
          style: TextStyle(
            fontSize: Dimensions.fontSizeSmall.sp,
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    return ListView.separated(
      controller: _scrollController,
      padding: EdgeInsets.only(top: 5.h, bottom: 20.h),
      itemCount: history.length + (controller.isLoadingMore ? 1 : 0),
      separatorBuilder: (_, _) => SizedBox(height: 10.h),
      itemBuilder: (context, index) {
        if (index >= history.length) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 12.h),
            child: const Center(child: CircularProgressIndicator.adaptive()),
          );
        }

        final injection = history[index];

        return _buildDoseItem(
          colorScheme,
          date: injection.takenAt!.formatDoseDate,
          amount: injection.dose.toString(),
        );
      },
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
