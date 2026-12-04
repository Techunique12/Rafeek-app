import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:rafeek_app/core/app_options/controllers/app_options_controller.dart';
import 'package:rafeek_app/core/widgets/custom_dropdown_field.dart';
import 'package:rafeek_app/core/widgets/custom_sheet_handle.dart';
import 'package:rafeek_app/core/widgets/custom_text_buttom.dart';
import 'package:rafeek_app/features/injection/controllers/injection_controller.dart';
import 'package:rafeek_app/features/injection/domain/models/injection_settings_model.dart';
import 'package:rafeek_app/util/dimensions.dart';

class InjectionSettingsWidget extends StatefulWidget {
  final InjectionSettingsModel settings;

  const InjectionSettingsWidget({super.key, required this.settings});

  @override
  State<InjectionSettingsWidget> createState() =>
      _InjectionSettingsWidgetState();
}

class _InjectionSettingsWidgetState extends State<InjectionSettingsWidget> {
  late bool isEnabled;
  String? injectionName;

  @override
  void initState() {
    super.initState();

    isEnabled = widget.settings.enabled;
    injectionName = widget.settings.injectionName;
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<InjectionController>(
      builder: (controller) {
        return Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const CustomSheetHandle(),

              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                value: isEnabled,
                onChanged: (value) {
                  setState(() {
                    isEnabled = value;
                  });
                },
                secondary: Icon(
                  Icons.vaccines_rounded,
                  color: const Color(0xFF8E6BC8),
                  size: Dimensions.iconSizeDefault.sp,
                ),
                title: Text(
                  'enable_injection'.tr,
                  style: TextStyle(
                    fontSize: Dimensions.fontSizeSmall.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  'manage_injection_treatment'.tr,
                  style: TextStyle(fontSize: Dimensions.fontSizeExtraSmall.sp),
                ),
              ),

              SizedBox(height: 20.h),

              GetBuilder<AppOptionsController>(
                builder: (appOptions) {
                  return CustomDropdownFormField<String>(
                    label: 'injection_name'.tr,
                    initialValue: injectionName,
                    icon: Icons.medication_outlined,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'please_select_injection'.tr;
                      }
                      return null;
                    },
                    items: appOptions.injectionNames.map((e) {
                      return DropdownMenuItem<String>(
                        value: e.key,
                        child: Text(
                          e.label,
                          style: TextStyle(
                            fontSize: Dimensions.fontSizeSmall.sp,
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        injectionName = value;
                      });
                    },
                  );
                },
              ),

              SizedBox(height: 25.h),

              CustomButtonWidget(
                onPressed: () async {
                  final currentEnabled =
                      controller.injectionSettings?.enabled ?? false;

                  if (!isEnabled && !currentEnabled) {
                    return;
                  }

                  if (isEnabled &&
                      (injectionName == null ||
                          injectionName!.trim().isEmpty)) {
                    return;
                  }

                  await controller.updateInjectionSettings(
                    isEnabled: isEnabled,
                    injectionName: isEnabled
                        ? injectionName!.trim()
                        : controller.injectionSettings?.injectionName ?? '',
                  );
                },
                buttonText: 'save'.tr,
                width: Dimensions.buttonWidth.sp,
                isLoading: controller.isUpdatingSettings,
              ),
            ],
          ),
        );
      },
    );
  }
}
