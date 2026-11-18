import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/features/progress/domain/models/progress_statistics_model.dart';
import 'package:rafeek_app/util/dimensions.dart';

class WeightProgressLineChart extends StatelessWidget {
  final List<WeightChartModel> weightChart;

  const WeightProgressLineChart({super.key, required this.weightChart});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isArabic = Get.locale?.languageCode == 'ar';

    final chartData = [...weightChart]
      ..sort((a, b) => a.date.compareTo(b.date));

    final chartDays = chartData.map((item) {
      return _getDayTranslation(item.date);
    }).toList();

    final weights = chartData.map((item) => item.weight).toList();

    final minWeight = weights.isEmpty ? 0.0 : weights.reduce(math.min);

    final maxWeight = weights.isEmpty ? 1.0 : weights.reduce(math.max);

    // Add padding so points do not touch the chart edges.
    final range = maxWeight - minWeight;
    final padding = range == 0 ? 1.0 : range * 0.2;

    final minY = weights.isEmpty ? 0.0 : minWeight - padding;
    final maxY = weights.isEmpty ? 1.0 : maxWeight + padding;

    final spots = List.generate(chartData.length, (index) {
      final x = isArabic
          ? (chartData.length - 1 - index).toDouble()
          : index.toDouble();

      return FlSpot(x, chartData[index].weight);
    });

    final chartDaysForDisplay = isArabic
        ? chartDays.reversed.toList()
        : chartDays;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(32.r),
        boxShadow: [
          BoxShadow(
            color: colorScheme.onSurface.withValues(alpha: 0.08),
            blurRadius: 12.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'weight_change_7_days'.tr,
            textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
            style: TextStyle(
              color: colorScheme.onSurface,
              fontSize: Dimensions.fontSizeLarge.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 20.h),

          if (chartData.isEmpty)
            SizedBox(
              height: 196.h,
              child: Center(
                child: Text(
                  'no_weight_chart_data'.tr,
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: Dimensions.fontSizeSmall.sp,
                  ),
                ),
              ),
            )
          else
            SizedBox(
              height: 196.h,
              width: double.infinity,
              child: LineChart(
                LineChartData(
                  minX: 0,
                  maxX: math.max(1, chartData.length - 1).toDouble(),
                  minY: minY,
                  maxY: maxY,
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: !isArabic,
                        reservedSize: 35.w,
                        interval: _getYInterval(minY, maxY),
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toStringAsFixed(1),
                            style: TextStyle(
                              color: colorScheme.onSurface.withValues(
                                alpha: 0.6,
                              ),
                              fontSize: 10.sp,
                            ),
                          );
                        },
                      ),
                    ),
                    rightTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: isArabic,
                        reservedSize: 35.w,
                        interval: _getYInterval(minY, maxY),
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toStringAsFixed(1),
                            style: TextStyle(
                              color: colorScheme.onSurface.withValues(
                                alpha: 0.6,
                              ),
                              fontSize: 10.sp,
                            ),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();

                          if (index < 0 ||
                              index >= chartDaysForDisplay.length) {
                            return const SizedBox.shrink();
                          }

                          return Padding(
                            padding: EdgeInsets.only(top: 8.h),
                            child: Text(
                              chartDaysForDisplay[index],
                              textDirection: isArabic
                                  ? TextDirection.rtl
                                  : TextDirection.ltr,
                              style: TextStyle(
                                color: colorScheme.onSurface.withValues(
                                  alpha: 0.6,
                                ),
                                fontSize: 10.sp,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipItems: (touchedSpots) {
                        return touchedSpots.map((spot) {
                          return LineTooltipItem(
                            '${spot.y.toStringAsFixed(1)} ${'kg'.tr}',
                            TextStyle(
                              color: Colors.white,
                              fontSize: Dimensions.fontSizeExtraSmall.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          );
                        }).toList();
                      },
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      curveSmoothness: 0.25,
                      color: const Color(0xffEA6C00),
                      barWidth: 3.w,
                      isStrokeCapRound: true,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, barData, index) {
                          return FlDotCirclePainter(
                            radius: 4.r,
                            color: const Color(0xffEA6C00),
                            strokeWidth: 2.w,
                            strokeColor: colorScheme.surface,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _getDayTranslation(String date) {
    final weekday = DateTime.parse(date).weekday;

    switch (weekday) {
      case DateTime.monday:
        return 'mon'.tr;
      case DateTime.tuesday:
        return 'tue'.tr;
      case DateTime.wednesday:
        return 'wed'.tr;
      case DateTime.thursday:
        return 'thu'.tr;
      case DateTime.friday:
        return 'fri'.tr;
      case DateTime.saturday:
        return 'sat'.tr;
      case DateTime.sunday:
        return 'sun'.tr;
      default:
        return '';
    }
  }

  double _getYInterval(double minY, double maxY) {
    final range = maxY - minY;

    if (range <= 0) return 1;

    return range / 4;
  }
}
