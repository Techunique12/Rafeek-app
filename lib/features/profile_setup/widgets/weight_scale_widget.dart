import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/features/profile_setup/controllers/profile_setup_controller.dart';
import 'package:rafeek_app/util/dimensions.dart';

class WeightScaleWidget extends StatefulWidget {
  const WeightScaleWidget({super.key});

  @override
  State<WeightScaleWidget> createState() => _WeightScaleWidgetState();
}

class _WeightScaleWidgetState extends State<WeightScaleWidget> {
  static const double _minValue = 30.0;
  static const double _maxValue = 200.0;
  static const double _pixelsPerTenth = 10.0;

  late final ScrollController _scrollController;
  late double _currentWeight;

  @override
  void initState() {
    super.initState();

    final controller = Get.find<ProfileSetupController>();

    _currentWeight = controller.weight;

    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;

      final offset = ((_currentWeight - _minValue) * 10 * _pixelsPerTenth);

      _scrollController.jumpTo(offset);
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final offset = _scrollController.offset;

    double weight = _minValue + (offset / _pixelsPerTenth) / 10;

    weight = (weight * 10).round() / 10;
    weight = weight.clamp(_minValue, _maxValue);

    if (weight == _currentWeight) return;

    setState(() {
      _currentWeight = weight;
    });

    Get.find<ProfileSetupController>().setWeight(weight);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            GetBuilder<ProfileSetupController>(
              builder: (controller) {
                return Text(
                  controller.weightUnit,
                  style: TextStyle(
                    fontSize: Dimensions.fontSizeExtraLarge.sp,
                    fontWeight: FontWeight.w600,
                    color: colorScheme.onSurfaceVariant,
                  ),
                );
              },
            ),
            SizedBox(width: 5.w),
            Text(
              _currentWeight.toStringAsFixed(1),
              style: TextStyle(
                fontSize: 72.sp,
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
          ],
        ),

        SizedBox(height: 30.h),

        SizedBox(
          height: 140.h,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final viewportWidth = constraints.maxWidth;
              final sidePadding = viewportWidth / 2;

              final scaleWidth =
                  ((_maxValue - _minValue) * 10 * _pixelsPerTenth) +
                  sidePadding * 2;

              return Stack(
                alignment: Alignment.center,
                children: [
                  SingleChildScrollView(
                    controller: _scrollController,
                    scrollDirection: Axis.horizontal,
                    reverse: true,
                    physics: const BouncingScrollPhysics(),
                    child: SizedBox(
                      width: scaleWidth,
                      height: 140.h,
                      child: CustomPaint(
                        painter: WeightScalePainter(
                          colorScheme: colorScheme,
                          pixelsPerTenth: _pixelsPerTenth,
                          minValue: _minValue,
                          maxValue: _maxValue,
                          sidePadding: sidePadding,
                        ),
                      ),
                    ),
                  ),

                  IgnorePointer(
                    child: SizedBox(
                      width: 16.w,
                      height: 140.h,
                      child: CustomPaint(
                        painter: WeightIndicatorPainter(
                          color: colorScheme.primary,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class WeightScalePainter extends CustomPainter {
  final ColorScheme colorScheme;
  final double pixelsPerTenth;
  final double minValue;
  final double maxValue;
  final double sidePadding;

  const WeightScalePainter({
    required this.colorScheme,
    required this.pixelsPerTenth,
    required this.minValue,
    required this.maxValue,
    required this.sidePadding,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final minorPaint = Paint()
      ..color = colorScheme.onSurfaceVariant.withValues(alpha: 0.45)
      ..strokeWidth = 1.5
      ..isAntiAlias = false;

    final mediumPaint = Paint()
      ..color = colorScheme.onSurfaceVariant.withValues(alpha: 0.45)
      ..strokeWidth = 1.5
      ..isAntiAlias = false;

    final majorPaint = Paint()
      ..color = colorScheme.onSurfaceVariant.withValues(alpha: 0.55)
      ..strokeWidth = 2.5
      ..isAntiAlias = false;

    final textPainter = TextPainter(textDirection: TextDirection.ltr);

    final totalTicks = ((maxValue - minValue) * 10).round();

    for (int i = 0; i <= totalTicks; i++) {
      final x = sidePadding + (i * pixelsPerTenth);

      final isMajor = i % 10 == 0;
      final isMedium = i % 5 == 0;

      double tickHeight = 30.h;

      if (isMajor) {
        tickHeight = 80.h;
      } else if (isMedium) {
        tickHeight = 55.h;
      }

      final y = (100.h - tickHeight) / 2;

      final paint = isMajor
          ? majorPaint
          : isMedium
          ? mediumPaint
          : minorPaint;

      canvas.drawLine(Offset(x, y), Offset(x, y + tickHeight), paint);

      // Odd Numbers Only

      if (i % 20 == 10) {
        final value = minValue + (i / 10);

        textPainter.text = TextSpan(
          text: value.toInt().toString(),
          style: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontSize: Dimensions.fontSizeSmall.sp,
            fontWeight: FontWeight.w600,
          ),
        );

        textPainter.layout();

        textPainter.paint(canvas, Offset(x - textPainter.width / 2, 110.h));
      }
    }
  }

  @override
  bool shouldRepaint(covariant WeightScalePainter oldDelegate) {
    return oldDelegate.colorScheme != colorScheme ||
        oldDelegate.sidePadding != sidePadding ||
        oldDelegate.minValue != minValue ||
        oldDelegate.maxValue != maxValue ||
        oldDelegate.pixelsPerTenth != pixelsPerTenth;
  }
}

class WeightIndicatorPainter extends CustomPainter {
  final Color color;

  const WeightIndicatorPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    const radius = 8.0;

    final centerX = size.width / 2;
    final bottomWidth = 4.w;
    final bottomHalfWidth = bottomWidth / 2;

    final narrowingStart = size.height * 0.15;

    final path = Path()
      ..moveTo(radius, 0)
      ..lineTo(size.width - radius, 0)
      ..quadraticBezierTo(size.width, 0, size.width, radius)
      // بداية التضييق من أعلى
      ..lineTo(size.width, narrowingStart)
      ..quadraticBezierTo(
        size.width,
        size.height * 0.75,
        centerX + bottomHalfWidth,
        size.height,
      )
      ..lineTo(centerX - bottomHalfWidth, size.height)
      ..quadraticBezierTo(0, size.height * 0.75, 0, narrowingStart)
      ..lineTo(0, radius)
      ..quadraticBezierTo(0, 0, radius, 0)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant WeightIndicatorPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
