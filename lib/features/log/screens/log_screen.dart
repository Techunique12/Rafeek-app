import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:rafeek_app/core/widgets/custom_text_buttom.dart';
import 'package:rafeek_app/features/log/controllers/log_controller.dart';
import 'package:rafeek_app/features/log/domain/models/meal_log_model.dart';
import 'package:rafeek_app/features/log/widgets/add_food_widget.dart';
import 'package:rafeek_app/helper/route_helper.dart';
import 'package:rafeek_app/util/dimensions.dart';
import 'package:rafeek_app/util/images.dart';

class LogScreen extends StatelessWidget {
  const LogScreen({super.key});

  static const Map<String, String> _mealEmojis = {
    'breakfast': '🌅',
    'lunch': '☀️',
    'dinner': '🌙',
    'snack': '🍎',
  };

  static const List<String> _mealOrder = [
    'breakfast',
    'lunch',
    'dinner',
    'snack',
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Dimensions.paddingSizeExtraLarge.w,
        ),
        child: GetBuilder<LogController>(
          builder: (logController) {
            if (logController.isLoading && logController.log == null) {
              return const Center(child: CircularProgressIndicator.adaptive());
            }

            final meals = logController.log?.meals;

            final entries = meals == null
                ? <MapEntry<String, MealModel>>[]
                : _getMealEntries(meals);

            return Column(
              children: [
                _buildHeader(colors, logController),
                SizedBox(height: 20.h),
                _buildActionButtons(colors, logController),
                SizedBox(height: 10.h),

                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return RefreshIndicator.adaptive(
                        onRefresh: logController.getTodayLog,
                        child: ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.only(top: 10.h),
                          children: entries.isEmpty
                              ? [
                                  SizedBox(
                                    height: constraints.maxHeight - 10.h,
                                    child: _buildEmptyLog(colors),
                                  ),
                                ]
                              : entries.map((entry) {
                                  return _buildMealCard(
                                    colors: colors,
                                    mealEntry: entry,
                                  );
                                }).toList(),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  List<MapEntry<String, MealModel>> _getMealEntries(
    Map<String, MealModel> meals,
  ) {
    final entries = _mealOrder
        .where((key) => meals.containsKey(key))
        .map((key) => MapEntry(key, meals[key]!))
        .toList();

    // Include any additional meal types returned by the API.
    for (final entry in meals.entries) {
      if (!_mealOrder.contains(entry.key)) {
        entries.add(entry);
      }
    }

    return entries;
  }

  Widget _buildHeader(ColorScheme colors, LogController logController) {
    return Container(
      height: 68.h,
      padding: EdgeInsets.symmetric(horizontal: 15.w),
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(32.r),
        boxShadow: [
          BoxShadow(
            color: colors.onSurface.withValues(alpha: 0.12),
            blurRadius: 12.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'today_log'.tr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white,
                fontSize: Dimensions.fontSizeDefault.sp,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Container(
            height: 32.h,
            width: 95.w,
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFF8DED7),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(
              '${logController.log?.totalCalories ?? 0} '
              '${'sos_calories'.tr}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.black,
                fontSize: Dimensions.fontSizeSmall.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(ColorScheme colors, LogController logController) {
    return Row(
      children: [
        Expanded(
          child: CustomButtonWidget(
            onPressed: () => logController.openMealCamera(),
            buttonText: 'scan_food'.tr,
            fontSize: Dimensions.fontSizeSmall.sp,
            icon: Icons.camera_alt_outlined,
            iconSize: Dimensions.iconSizeDefault.sp,
            textColor: colors.surface,
            iconColor: colors.surface,
            color: colors.onSurface,
            height: 44.h,
            radius: Dimensions.radiusExtraLarge.r,
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: CustomButtonWidget(
            onPressed: () => Get.toNamed(RouteHelper.addMeal),
            buttonText: 'add_meal'.tr,
            textColor: colors.primary,
            fontSize: Dimensions.fontSizeSmall.sp,
            icon: Icons.add,
            iconColor: colors.primary,
            iconSize: Dimensions.iconSizeDefault.sp,
            height: 44.h,
            radius: Dimensions.radiusExtraLarge.r,
            transparent: true,
            isBorder: true,
            borderColor: colors.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildMealCard({
    required ColorScheme colors,
    required MapEntry<String, MealModel> mealEntry,
  }) {
    final mealModel = mealEntry.value;
    final mealName = mealEntry.value.label ?? '';
    final mealKey = mealEntry.key;
    final emoji = _mealEmojis[mealKey] ?? '🍽️';

    return Container(
      padding: EdgeInsets.all(Dimensions.paddingSizeDefault.w),
      margin: EdgeInsets.only(bottom: Dimensions.paddingSizeDefault.h),
      decoration: BoxDecoration(
        color: colors.surface,
        boxShadow: [
          BoxShadow(
            color: colors.onSurface.withValues(alpha: 0.12),
            blurRadius: 12.r,
            offset: Offset(0, 4.h),
          ),
        ],
        borderRadius: BorderRadius.circular(32.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '$emoji  $mealName',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: Dimensions.fontSizeSmall.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              if (mealModel.items?.isNotEmpty == true)
                Text(
                  '${mealModel.calories ?? 0} '
                  '${'sos_calories'.tr}',
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: Dimensions.fontSizeExtraSmall.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              SizedBox(width: 4.w),
              IconButton(
                onPressed: () {
                  _showAddFoodSheet(
                    colors: colors,
                    mealKey: mealKey,
                    mealName: mealName,
                  );
                },
                constraints: BoxConstraints(minWidth: 36.w, minHeight: 36.h),
                padding: EdgeInsets.zero,
                style: IconButton.styleFrom(
                  backgroundColor: colors.primaryContainer.withValues(
                    alpha: 0.1,
                  ),
                ),
                icon: Icon(
                  Icons.add,
                  color: colors.primary,
                  size: Dimensions.iconSizeDefault.sp,
                ),
              ),
            ],
          ),
          SizedBox(height: 5.h),
          if (mealModel.items?.isNotEmpty == true)
            ...mealModel.items!.map(
              (item) => Padding(
                padding: EdgeInsets.only(bottom: 6.h),
                child: _buildFoodItem(colors: colors, item: item),
              ),
            )
          else
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 5.h),
              child: Text(
                'no_meals_added_today'.tr,
                style: TextStyle(
                  color: colors.outlineVariant,
                  fontSize: Dimensions.fontSizeSmall.sp,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFoodItem({
    required ColorScheme colors,
    required MealItemModel item,
  }) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Dimensions.radiusLarge.r),
        color: colors.primaryContainer.withValues(alpha: 0.1),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              item.name ?? '',
              style: TextStyle(
                color: colors.onSurface,
                fontSize: Dimensions.fontSizeSmall.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Text(
            '${item.calories ?? 0} ${'calories_short'.tr}',
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: Dimensions.fontSizeExtraSmall.sp,
            ),
          ),
        ],
      ),
    );
  }

  void _showAddFoodSheet({
    required ColorScheme colors,
    required String mealKey,
    required String mealName,
  }) {
    Get.bottomSheet(
      AddFoodWidget(mealKey: mealKey, mealName: mealName),
      isScrollControlled: true,
      ignoreSafeArea: false,
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(Dimensions.radiusDefault.r),
        ),
      ),
    );
  }

  Widget _buildEmptyLog(ColorScheme colors) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 35.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(Images.noLog, width: 120.w),
            SizedBox(height: 24.h),
            Text(
              'no_log_today'.tr,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.onSurface,
                fontSize: Dimensions.fontSizeDefault.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              'no_meals_added_today'.tr,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.outlineVariant,
                fontSize: Dimensions.fontSizeSmall.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
