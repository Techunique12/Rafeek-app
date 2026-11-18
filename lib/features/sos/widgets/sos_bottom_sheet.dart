import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/core/widgets/custom_sheet_handle.dart';
import 'package:rafeek_app/core/widgets/custom_text_buttom.dart';
import 'package:rafeek_app/features/navigation/controllers/navigation_controller.dart';
import 'package:rafeek_app/util/dimensions.dart';

import '../controllers/sos_controller.dart';

class SosBottomSheet extends GetView<SosController> {
  const SosBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<SosController>(
      builder: (controller) {
        return PopScope(
          canPop: controller.sosResponse == null,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;

            if (controller.sosResponse != null) controller.backToFeelings();
          },
          child: SafeArea(
            child: AnimatedSize(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              child: Container(
                width: double.infinity,
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.85,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomSheetHandle(),
                    const SizedBox(height: 15),
                    ListTile(
                      leading: Container(
                        width: 42.w,
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.emergency_rounded,
                          color: Colors.white,
                          size: Dimensions.iconSizeExtraLarge.sp,
                        ),
                      ),
                      title: Text(
                        'sos_title'.tr,
                        style: TextStyle(
                          fontSize: Dimensions.fontSizeDefault.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        'sos_subtitle'.tr,
                        style: TextStyle(
                          fontSize: Dimensions.fontSizeSmall.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: _buildContent(context, controller),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildContent(BuildContext context, SosController controller) {
    if (controller.isLoadingFeelings && controller.feelings.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(Dimensions.paddingSizeExtraOverLarge),
        child: Center(child: CircularProgressIndicator.adaptive()),
      );
    }

    if (controller.isLoadingSuggestions) {
      return const Padding(
        padding: EdgeInsets.all(Dimensions.paddingSizeExtraOverLarge),
        child: Center(child: CircularProgressIndicator.adaptive()),
      );
    }

    if (controller.errorMessage != null) {
      return Column(
        children: [
          Text(controller.errorMessage?.tr ?? ''),
          const SizedBox(height: 12),
          CustomButtonWidget(
            onPressed: controller.showSuggestions
                ? () {
                    final key = controller.sosResponse?.feeling.key;
                    if (key != null) {
                      controller.selectFeeling(key);
                    }
                  }
                : controller.getFeelings,
            buttonText: 'sos_retry'.tr,
            textColor: Theme.of(context).primaryColor,
            fontSize: Dimensions.fontSizeSmall.sp,
            transparent: true,
            isBorder: true,
            borderColor: Theme.of(context).primaryColor,
          ),
        ],
      );
    }

    if (controller.sosResponse != null) {
      return _buildSuggestions(context, controller);
    }

    return _buildFeelings(context, controller);
  }

  Widget _buildFeelings(BuildContext context, SosController controller) {
    if (controller.feelings.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          'sos_no_feelings'.tr,
          style: TextStyle(fontSize: Dimensions.fontSizeSmall.sp),
        ),
      );
    }

    return Column(
      children: controller.feelings.map((feeling) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => controller.selectFeeling(feeling.key),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).inputDecorationTheme.fillColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                feeling.label,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSuggestions(BuildContext context, SosController controller) {
    final response = controller.sosResponse!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(
              context,
            ).colorScheme.primaryContainer.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  response.feeling.label,
                  style: TextStyle(
                    fontSize: Dimensions.fontSizeDefault.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                '${response.snackCalories} ${'sos_calories'.tr}',
                style: TextStyle(
                  fontSize: Dimensions.fontSizeSmall.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'sos_suggestions_title'.tr,
          style: TextStyle(
            fontSize: Dimensions.fontSizeDefault.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 16),
        ...response.suggestions.map((suggestion) {
          final isTalkAction = suggestion.action == 'lets_talk';

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: isTalkAction
                  ? () {
                      Get.back();
                      final navigationController =
                          Get.find<NavigationController>();

                      // افتح شاشة Companion هنا.
                      navigationController.changeTabIndex(2);
                    }
                  : null,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).inputDecorationTheme.fillColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        suggestion.text,
                        style: TextStyle(fontSize: Dimensions.fontSizeSmall.sp),
                      ),
                    ),
                    if (isTalkAction) const Icon(Icons.arrow_forward),
                  ],
                ),
              ),
            ),
          );
        }),
        const SizedBox(height: 12),
        CustomButtonWidget(
          onPressed: controller.backToFeelings,
          buttonText: 'sos_back'.tr,
          radius: Dimensions.radiusExtraLarge.r,
          height: 44.h,
          width: 326.w,
          transparent: true,
          isBorder: true,
        ),
        const SizedBox(height: 12),
        CustomButtonWidget(
          onPressed: controller.isSavingFeelingBetter
              ? null
              : () async {
                  await controller.feelBetter();
                },
          buttonText: 'sos_feel_better'.tr,
          radius: Dimensions.radiusExtraLarge.r,
          height: 44.h,
          width: 326.w,
          isLoading: controller.isSavingFeelingBetter,
        ),
      ],
    );
  }
}
