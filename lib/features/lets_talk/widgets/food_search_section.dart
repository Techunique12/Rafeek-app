import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/core/widgets/custom_text_field.dart';
import 'package:rafeek_app/features/lets_talk/controllers/lets_talk_controller.dart';
import 'package:rafeek_app/features/lets_talk/widgets/food_item_card.dart';
import 'package:rafeek_app/util/dimensions.dart';

class FoodSearchSection extends StatelessWidget {
  final LetsTalkController controller;
  final ScrollController scrollController;

  const FoodSearchSection({
    super.key,
    required this.controller,
    required this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'craving_prompt'.tr,
          style: TextStyle(fontSize: Dimensions.fontSizeSmall.sp),
        ),
        SizedBox(height: 15.h),
        CustomTextField(
          hint: 'craving_examples'.tr,
          prefixIcon: Icons.search,
          controller: controller.searchController,
          onChanged: controller.onSearchChanged,
        ),
        SizedBox(height: 15.h),
        Expanded(
          child: controller.isLoading && controller.foods.isEmpty
              ? const Center(
                  child: CircularProgressIndicator.adaptive(),
                )
              : controller.foodsError != null && controller.foods.isEmpty
                  ? Center(
                      child: Text(
                        controller.foodsError!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: colorScheme.error,
                          fontSize: Dimensions.fontSizeSmall.sp,
                        ),
                      ),
                    )
                  : controller.foods.isEmpty
                      ? Center(
                          child: Text(
                            'no_results_found'.tr,
                            style: TextStyle(
                              color: colorScheme.outlineVariant,
                              fontSize: Dimensions.fontSizeSmall.sp,
                            ),
                          ),
                        )
                      : ListView.builder(
                          controller: scrollController,
                          itemCount: controller.foods.length +
                              (controller.hasMorePages ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index >= controller.foods.length) {
                              return Padding(
                                padding: EdgeInsets.symmetric(vertical: 12.h),
                                child: const Center(
                                  child: CircularProgressIndicator.adaptive(),
                                ),
                              );
                            }

                            final food = controller.foods[index];
                            final calories = food.calories.round();

                            return FoodItemCard(
                              food: food,
                              percentage: controller
                                  .percentageOfRemaining(calories),
                              isHigh: controller.isHighRemaining(calories),
                              isDark: Get.isDarkMode,
                              colorScheme: colorScheme,
                              onTap: () => controller.selectFood(food),
                            );
                          },
                        ),
        ),
      ],
    );
  }
}
