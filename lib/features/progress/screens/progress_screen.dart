import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:rafeek_app/core/widgets/custom_card_widget.dart';
import 'package:rafeek_app/core/widgets/custom_text_buttom.dart';
import 'package:rafeek_app/core/widgets/custom_text_field.dart';
import 'package:rafeek_app/features/progress/controllers/progress_controller.dart';
import 'package:rafeek_app/features/progress/domain/models/progress_item_model.dart';
import 'package:rafeek_app/features/progress/domain/models/progress_statistics_model.dart';
import 'package:rafeek_app/features/progress/widgets/progress_card.dart';
import 'package:rafeek_app/features/progress/widgets/weight_progress_line_chart.dart';
import 'package:rafeek_app/util/dimensions.dart';
import 'package:rafeek_app/util/images.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GetBuilder<ProgressController>(
      builder: (controller) {
        final statistics = controller.progressStatistics;

        return RefreshIndicator.adaptive(
          onRefresh: () async {
            return controller.getProgressStatistics();
          },
          child: SafeArea(
            child: ListView(
              padding: EdgeInsetsDirectional.fromSTEB(
                Dimensions.paddingSizeExtraLarge.w,
                0,
                Dimensions.paddingSizeExtraLarge.w,
                40.h,
              ),
              children: [
                progressHeader(colorScheme),
                SizedBox(height: 20.h),

                if (controller.isLoading && statistics == null)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: CircularProgressIndicator.adaptive(),
                    ),
                  )
                else if (statistics == null)
                  _buildEmptyState(context, controller)
                else ...[
                  progressGrid(_buildProgressItems(statistics)),
                  SizedBox(height: 20.h),

                  // The chart must accept the API's weightChart list.
                  WeightProgressLineChart(weightChart: statistics.weightChart),

                  SizedBox(height: 15.h),
                  weightEntryCard(controller),
                  SizedBox(height: 15.h),
                  weeklyCommitmentCard(colorScheme, statistics.week),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  List<ProgressItemModel> _buildProgressItems(
    ProgressStatisticsModel statistics,
  ) {
    final weightUnit = statistics.weightUnit;
    return [
      ProgressItemModel(
        value: statistics.currentWeight.toStringAsFixed(1),
        unit: weightUnit,
        title: 'current_weight',
        image: Images.weightIcon,
      ),
      ProgressItemModel(
        value: statistics.bmi.toStringAsFixed(1),
        title: 'bmi',
        image: Images.bmlIcon,
      ),
      ProgressItemModel(
        value: '${statistics.weeklyCommitmentPercent}%',
        title: 'weekly_commitment',
        image: Images.commitmentIcon,
      ),
      ProgressItemModel(
        value: '${statistics.bodyFatPercent}%',
        title: 'body_fat_percentage',
        image: Images.fatIcon,
      ),
      ProgressItemModel(
        value: statistics.totalWeightLost.toStringAsFixed(1),
        unit: weightUnit,
        title: 'total_weight_loss',
        image: Images.weightLossIcon,
      ),
      ProgressItemModel(
        value: statistics.averageCalories.toString(),
        unit: '',
        title: 'average_calories',
        image: Images.caloriesIcon,
      ),
    ];
  }

  Widget _buildEmptyState(BuildContext context, ProgressController controller) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 40.h),
      child: Column(
        children: [
          Icon(
            Icons.query_stats_rounded,
            size: 44.sp,
            color: colorScheme.onSurfaceVariant,
          ),
          SizedBox(height: 12.h),
          Text(
            'no_data'.tr,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: Dimensions.fontSizeDefault.sp,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 12.h),
          TextButton(
            onPressed: controller.getProgressStatistics,
            child: Text('retry'.tr),
          ),
        ],
      ),
    );
  }

  Widget progressHeader(ColorScheme colorScheme) {
    return Container(
      height: 68.h,
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 18.w),
      alignment: AlignmentDirectional.centerStart,
      decoration: BoxDecoration(
        color: colorScheme.primary,
        borderRadius: BorderRadius.circular(32.r),
        boxShadow: [
          BoxShadow(
            color: colorScheme.onSurface.withValues(alpha: 0.10),
            blurRadius: 12.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Text(
        'progress'.tr,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: Colors.white,
          fontSize: Dimensions.fontSizeDefault.sp,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget progressGrid(List<ProgressItemModel> items) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: items.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12.w,
        mainAxisSpacing: 12.h,
        mainAxisExtent: 101.h,
      ),
      itemBuilder: (context, index) {
        final item = items[index];

        return ProgressCard(
          value: item.value,
          title: item.title.tr,
          unit: item.unit?.tr,
          image: item.image,
        );
      },
    );
  }

  Widget weightEntryCard(ProgressController controller) {
    return CustomCardWidget(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: CustomTextField(
              label: 'log_today_weight'.tr,
              hint: '0.0',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              suffixWidget: Padding(
                padding: EdgeInsetsDirectional.only(end: 12.w),
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    controller.progressStatistics?.weightUnit.tr ?? '',
                    style: TextStyle(fontSize: Dimensions.fontSizeDefault.sp),
                  ),
                ),
              ),

              textInputAction: TextInputAction.done,
              onSubmitted: (_) => controller.logTodayWeight(),
              controller: controller.weightController,
              validator: (value) {
                final weight = double.tryParse(value!.trim());

                if (weight == null || !weight.isFinite) {
                  return null;
                }

                return null;
              },
            ),
          ),
          SizedBox(width: 8.w),
          CustomButtonWidget(
            onPressed: () => controller.logTodayWeight(),
            height: 44.h,
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            radius: Dimensions.radiusExtraLarge.r,
            buttonText: 'save'.tr,
            fontSize: Dimensions.fontSizeSmall.sp,
            isLoading: controller.logWeightLoading,
          ),
        ],
      ),
    );
  }

  Widget weeklyCommitmentCard(
    ColorScheme colorScheme,
    List<WeeklyStatisticsModel> week,
  ) {
    return CustomCardWidget(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'weekly_commitment'.tr,
            style: TextStyle(
              fontSize: Dimensions.fontSizeDefault.sp,
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 14.h),
          SizedBox(
            height: 62.h,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: week.map((item) {
                return commitmentDay(
                  colorScheme,
                  day: _dayKeyFromDate(item.date),
                  isCompleted: item.committed,
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  String _dayKeyFromDate(String date) {
    final weekday = DateTime.parse(date).weekday;

    switch (weekday) {
      case DateTime.monday:
        return 'mon';
      case DateTime.tuesday:
        return 'tue';
      case DateTime.wednesday:
        return 'wed';
      case DateTime.thursday:
        return 'thu';
      case DateTime.friday:
        return 'fri';
      case DateTime.saturday:
        return 'sat';
      case DateTime.sunday:
        return 'sun';
      default:
        return 'mon';
    }
  }

  Widget commitmentDay(
    ColorScheme colorScheme, {
    required String day,
    required bool isCompleted,
  }) {
    final backgroundColor = isCompleted
        ? colorScheme.primary
        : colorScheme.onSurface.withValues(alpha: 0.10);

    final foregroundColor = isCompleted
        ? colorScheme.onPrimary
        : colorScheme.onSurfaceVariant;

    return SizedBox(
      width: 40.w,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 32.w,
            width: 32.w,
            decoration: BoxDecoration(
              color: backgroundColor,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              isCompleted ? Icons.check_rounded : Icons.remove_rounded,
              size: 19.sp,
              color: foregroundColor,
            ),
          ),
          SizedBox(height: 5.h),
          Text(
            day.tr,
            maxLines: 1,
            softWrap: false,
            textAlign: TextAlign.center,
            overflow: TextOverflow.visible,
            style: TextStyle(
              fontSize: Dimensions.fontSizeExtraSmall.sp,
              fontWeight: FontWeight.w500,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
