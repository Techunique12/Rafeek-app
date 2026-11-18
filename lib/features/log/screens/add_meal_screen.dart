import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/core/widgets/custom_text_buttom.dart';
import 'package:rafeek_app/core/widgets/custom_text_field.dart';
import 'package:rafeek_app/features/log/controllers/log_controller.dart';
import 'package:rafeek_app/features/log/domain/models/custom_meal_request_model.dart';
import 'package:rafeek_app/util/dimensions.dart';

class AddMealScreen extends StatefulWidget {
  const AddMealScreen({super.key});

  @override
  State<AddMealScreen> createState() => _AddMealScreenState();
}

class _AddMealScreenState extends State<AddMealScreen> {
  TextEditingController mealName = TextEditingController();
  TextEditingController mealProtein = TextEditingController();
  TextEditingController mealCarbs = TextEditingController();
  TextEditingController mealFats = TextEditingController();

  final GlobalKey<FormState> _formState = GlobalKey<FormState>();

  @override
  void dispose() {
    mealName.dispose();
    mealProtein.dispose();
    mealCarbs.dispose();
    mealFats.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'add_meal'.tr,
          style: TextStyle(
            fontSize: Dimensions.fontSizeLarge.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: GetBuilder<LogController>(
        builder: (logController) {
          return CustomButtonWidget(
            onPressed: () async {
              if (_formState.currentState!.validate()) {
                final meal = CustomMealRequestModel(
                  name: mealName.text,
                  protein: int.tryParse(mealProtein.text),
                  carbs: int.tryParse(mealCarbs.text),
                  fat: int.tryParse(mealFats.text),
                );

                await logController.addCustomMeal(meal);
              }
            },
            buttonText: 'add_meal_button'.tr,
            width: Dimensions.buttonWidth.w,
            height: Dimensions.buttonHeight.h,
            radius: Dimensions.radiusExtraLarge.r,
            isLoading: logController.isAddingMeal,
          );
        },
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Dimensions.paddingSizeDefault,
        ),
        child: Form(
          key: _formState,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomTextField(
                label: 'meal_name'.tr,
                hint: 'enter_meal_name'.tr,
                controller: mealName,
                required: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'meal_name_is_required'.tr;
                  }
                  return null;
                },
              ),
              SizedBox(height: 12.h),
              Row(
                children: [
                  Expanded(
                    child: CustomTextField(
                      label: 'carbs'.tr,
                      hint: 'enter_carbs'.tr,
                      controller: mealCarbs,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                    ),
                  ),
                  SizedBox(width: 12.h),
                  Expanded(
                    child: CustomTextField(
                      label: 'protein'.tr,
                      hint: 'enter_protein'.tr,
                      controller: mealProtein,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),

              SizedBox(
                width: 168.w,
                child: CustomTextField(
                  label: 'fats'.tr,
                  hint: 'enter_fats'.tr,
                  controller: mealFats,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
