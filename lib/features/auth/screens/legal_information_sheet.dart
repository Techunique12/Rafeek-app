import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/core/enums/legal_information_type.dart';
import 'package:rafeek_app/core/widgets/custom_segmented_control.dart';

import 'package:rafeek_app/util/dimensions.dart';
import 'package:rafeek_app/core/widgets/custom_sheet_handle.dart';

class LegalInformationSheet extends StatefulWidget {
  final LegalInformationType type;

  const LegalInformationSheet({
    super.key,
    this.type = LegalInformationType.all,
  });

  @override
  State<LegalInformationSheet> createState() => _LegalInformationSheetState();
}

class _LegalInformationSheetState extends State<LegalInformationSheet> {
  late int _selectedIndex;

  final List<String> _contents = ['terms_content', 'privacy_policy_content'];

  @override
  void initState() {
    super.initState();

    _selectedIndex = widget.type == LegalInformationType.privacy ? 1 : 0;
  }

  bool get _showAll => widget.type == LegalInformationType.all;

  int get _currentIndex {
    if (!_showAll && widget.type == LegalInformationType.privacy) {
      return 1;
    }

    return _selectedIndex;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DraggableScrollableSheet(
      expand: false,
      maxChildSize: 0.9,
      minChildSize: 0.7,
      initialChildSize: 0.8,
      builder: (context, scrollController) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(child: CustomSheetHandle()),

            // Segmented Control
            if (_showAll) ...[
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: Dimensions.paddingSizeDefault.w,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: CustomSegmentedControl<int>(
                    groupValue: _selectedIndex,
                    labels: {
                      0: 'terms_and_conditions'.tr,
                      1: 'privacy_policy'.tr,
                    },
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    thumbColor: theme.colorScheme.surface,
                    selectedTextColor: theme.primaryColor,
                    onValueChanged: (value) {
                      setState(() {
                        _selectedIndex = value;
                      });
                    },
                  ),
                ),
              ),

              SizedBox(height: Dimensions.paddingSizeDefault.h),
            ] else
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: Dimensions.paddingSizeDefault.w,
                ),
                child: Text(
                  _currentIndex == 0
                      ? 'terms_and_conditions'.tr
                      : 'privacy_policy'.tr,
                  style: TextStyle(
                    color: theme.primaryColor,
                    fontSize: Dimensions.fontSizeDefault.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                controller: scrollController,
                physics: ClampingScrollPhysics(),
                padding: EdgeInsets.symmetric(
                  horizontal: Dimensions.paddingSizeDefault.w,
                  vertical: Dimensions.paddingSizeDefault.h,
                ),
                child: SelectableText(
                  _contents[_currentIndex].trParams({
                    'time': 'November 4, 2026',
                  }),
                  style: TextStyle(
                    fontSize: Dimensions.fontSizeDefault.sp,
                    height: 1.6,
                    color: theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
