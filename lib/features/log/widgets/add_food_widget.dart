import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:rafeek_app/core/widgets/custom_sheet_handle.dart';
import 'package:rafeek_app/core/widgets/custom_text_buttom.dart';
import 'package:rafeek_app/core/widgets/custom_text_field.dart';

import 'package:rafeek_app/features/log/controllers/log_controller.dart';

import 'package:rafeek_app/util/dimensions.dart';

class AddFoodWidget extends StatefulWidget {
  final String mealKey;
  final String mealName;

  const AddFoodWidget({
    super.key,
    required this.mealKey,
    required this.mealName,
  });

  @override
  State<AddFoodWidget> createState() => _AddFoodWidgetState();
}

class _AddFoodWidgetState extends State<AddFoodWidget> {
  final TextEditingController _searchController = TextEditingController();

  final ScrollController _scrollController = ScrollController();

  late final LogController _logController;

  @override
  void initState() {
    super.initState();

    _logController = Get.find<LogController>();

    _scrollController.addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _logController.searchFoods('');
      }
    });
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    if (_scrollController.position.extentAfter < 200) {
      _logController.loadMoreFoods();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _logController.clearSelectedFoods();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GetBuilder<LogController>(
      builder: (controller) {
        return Container(
          height: 715.h,
          padding: EdgeInsets.symmetric(
            horizontal: Dimensions.paddingSizeDefault.w,
          ),
          child: Column(
            children: [
              const CustomSheetHandle(),

              SizedBox(height: 8.h),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'add_food_to_meal'.trParams({'meal': widget.mealName}),
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontSize: Dimensions.fontSizeDefault.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (controller.selectedFoods.isNotEmpty)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        '${'selected_foods'.tr}: ${controller.selectedFoods.length}',
                        style: TextStyle(
                          color: colorScheme.primary,
                          fontSize: Dimensions.fontSizeSmall.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),

              SizedBox(height: 12.h),

              CustomTextField(
                controller: _searchController,
                hint: 'search_food'.tr,
                prefixIcon: Icons.search,
                onChanged: controller.onSearchChanged,
              ),

              SizedBox(height: 12.h),

              SizedBox(height: 10.h),

              Expanded(child: _buildFoodsList(controller, colorScheme)),

              SizedBox(height: 12.h),

              CustomButtonWidget(
                onPressed: () =>
                    controller.addSelectedFoods(mealType: widget.mealKey),
                width: Dimensions.buttonWidth.w,
                height: Dimensions.buttonHeight.h,
                buttonText: 'add_food_button'.tr,
                radius: Dimensions.radiusLarge.r,
                isLoading: controller.isAddingFoods,
              ),

              SizedBox(height: 12.h),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFoodsList(LogController controller, ColorScheme colorScheme) {
    if (controller.isFoodsLoading && controller.foods.isEmpty) {
      return const Center(child: CircularProgressIndicator.adaptive());
    }

    if (controller.foodsError != null && controller.foods.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              controller.foodsError!,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontSize: Dimensions.fontSizeSmall.sp,
              ),
            ),

            SizedBox(height: 12.h),

            TextButton(
              onPressed: () {
                controller.searchFoods(_searchController.text);
              },
              child: Text('retry'.tr),
            ),
          ],
        ),
      );
    }

    if (controller.foods.isEmpty) {
      return Center(
        child: Text(
          'no_food_results'.tr,
          style: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontSize: Dimensions.fontSizeSmall.sp,
          ),
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: EdgeInsets.only(bottom: 12.h),
      itemCount: controller.foods.length + (controller.isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= controller.foods.length) {
          return Padding(
            padding: EdgeInsets.all(12.h),
            child: const Center(child: CircularProgressIndicator.adaptive()),
          );
        }

        final food = controller.foods[index];

        final bool isSelected = controller.selectedFoods.containsKey(food.id);

        return Container(
          margin: EdgeInsets.only(bottom: 12.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge.r),
            boxShadow: [
              BoxShadow(
                color: colorScheme.onSurface.withValues(alpha: 0.12),
                blurRadius: 12.r,
                offset: Offset(0, 4.h),
              ),
            ],
          ),
          child: Material(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge.r),
            clipBehavior: Clip.antiAlias,
            child: CheckboxListTile(
              value: isSelected,
              onChanged: (value) {
                controller.toggleFood(food, value);
              },
              activeColor: colorScheme.primary,
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 10.w,
                vertical: 4.h,
              ),
              title: Text(
                '${food.name} ${food.servingGrams}${'gram'.tr}',
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontSize: Dimensions.fontSizeDefault.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
              subtitle: Padding(
                padding: EdgeInsets.only(top: 5.h),
                child: Text(
                  '${'protein_amount'.trParams({'amount': '${food.protein}'})} • '
                  '${'carbs_amount'.trParams({'amount': '${food.carbs}'})}',
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: Dimensions.fontSizeSmall.sp,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
