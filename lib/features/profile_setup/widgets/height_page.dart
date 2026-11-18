import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:rafeek_app/features/profile_setup/controllers/profile_setup_controller.dart';
import 'package:rafeek_app/util/dimensions.dart';

class HeightPage extends StatefulWidget {
  const HeightPage({super.key});

  @override
  State<HeightPage> createState() => _HeightPageState();
}

class _HeightPageState extends State<HeightPage> {
  static const int _minHeight = 100;
  static const int _maxHeight = 220;

  static const double _itemHeight = 120;

  late final FixedExtentScrollController _scrollController;

  late int _selectedHeight;

  @override
  void initState() {
    super.initState();

    final controller = Get.find<ProfileSetupController>();

    _selectedHeight = controller.height.round();

    final initialIndex = _selectedHeight - _minHeight;

    _scrollController = FixedExtentScrollController(initialItem: initialIndex);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  double _getDistance(int index) {
    if (!_scrollController.hasClients) {
      final selectedIndex = _selectedHeight - _minHeight;
      return (index - selectedIndex).abs().toDouble();
    }

    final currentIndex = _scrollController.selectedItem.toDouble();
    return (index - currentIndex).abs();
  }

  double _getFontSize(double distance) {
    if (distance <= 0.2) {
      return 0.sp; // إخفاء الرقم خلف الكارد البرتقالي
    }
    if (distance <= 1) {
      return 60.sp;
    }
    if (distance <= 2) {
      return 30.sp;
    }
    return 20.sp;
  }

  double _getOpacity(double distance) {
    if (distance <= 0.2) {
      return 0; // إخفاء الرقم الأساسي
    }
    if (distance <= 1) {
      return 0.55;
    }
    if (distance <= 2) {
      return 0.35;
    }
    return 0.25;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Stack(
      alignment: Alignment.center,
      children: [
        ListWheelScrollView.useDelegate(
          controller: _scrollController,
          itemExtent: _itemHeight.h,
          diameterRatio: 1.8,
          perspective: 0.003,
          physics: const FixedExtentScrollPhysics(),
          onSelectedItemChanged: (index) {
            final height = (_minHeight + index).clamp(_minHeight, _maxHeight);

            setState(() {
              _selectedHeight = height;
            });

            Get.find<ProfileSetupController>().setHeight(height);
            HapticFeedback.selectionClick();
          },
          childDelegate: ListWheelChildBuilderDelegate(
            childCount: _maxHeight - _minHeight + 1,
            builder: (context, index) {
              final height = _minHeight + index;
              final distance = _getDistance(index);

              // إظهار تقريباً 7 أرقام (3 فوق، 3 تحت، وواحد في المنتصف)
              if (distance > 3) {
                return const SizedBox.shrink();
              }

              final opacity = _getOpacity(distance);
              final fontSize = _getFontSize(distance);

              return Center(
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 80),
                  opacity: opacity,
                  child: Text(
                    '$height',
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontSize: fontSize,
                      fontWeight: FontWeight.w700,
                      height: 1,
                      letterSpacing: -1.sp,
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        IgnorePointer(
          child: Container(
            width: 285.w,
            height: 160.h,
            decoration: BoxDecoration(
              color: colorScheme.primary,
              borderRadius: BorderRadius.circular(48.r),
            ),
            alignment: Alignment.center,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  'CM',
                  style: TextStyle(
                    color: colorScheme.onPrimary,
                    fontSize: Dimensions.fontSizeSmall.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(width: 6.w),
                Text(
                  '$_selectedHeight',
                  style: TextStyle(
                    color: colorScheme.onPrimary,
                    fontSize: 128.sp,
                    fontWeight: FontWeight.w800,
                    height: 1,
                    letterSpacing: -2.5.sp,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
