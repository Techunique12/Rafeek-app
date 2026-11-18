import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/features/lets_talk/controllers/lets_talk_controller.dart';
import 'package:rafeek_app/features/lets_talk/widgets/decision_making_section.dart';
import 'package:rafeek_app/features/lets_talk/widgets/food_search_section.dart';
import 'package:rafeek_app/features/lets_talk/widgets/lets_talk_header.dart';
import 'package:rafeek_app/features/lets_talk/widgets/meal_quantity_selector.dart';
import 'package:rafeek_app/features/lets_talk/widgets/selected_meal_card.dart';
import 'package:rafeek_app/util/dimensions.dart';

class LetsTalkScreen extends StatefulWidget {
  const LetsTalkScreen({super.key});

  @override
  State<LetsTalkScreen> createState() => _LetsTalkScreenState();
}

class _LetsTalkScreenState extends State<LetsTalkScreen> {
  late final ScrollController _scrollController;
  LetsTalkController? _letsTalkController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      _letsTalkController?.loadMoreFoods();
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<LetsTalkController>(
      builder: (controller) {
        _letsTalkController = controller;
        final selectedFood = controller.selectedFood;

        return PopScope(
          canPop: controller.selectedFood == null,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;

            if (controller.showDecision) {
              controller.backToQuantity();
              return;
            }
            controller.backToSearch();
          },
          child: Scaffold(
            appBar: AppBar(
              title: Text(
                "let's_talk".tr,
                style: TextStyle(
                  fontSize: Dimensions.fontSizeLarge.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            body: IgnorePointer(
              ignoring:
                  controller.isLoading ||
                  controller.isAnalyzing ||
                  controller.isSavingMeal,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: Dimensions.paddingSizeExtraLarge.w,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LetsTalkHeader(controller: controller),
                    SizedBox(height: 18.h),
                    if (selectedFood == null)
                      Expanded(
                        child: FoodSearchSection(
                          controller: controller,
                          scrollController: _scrollController,
                        ),
                      )
                    else ...[
                      SelectedMealCard(controller: controller),
                      SizedBox(height: 18.h),
                      Expanded(
                        child: SingleChildScrollView(
                          child: controller.showDecision
                              ? DecisionMakingSection(controller: controller)
                              : MealQuantitySelector(controller: controller),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
