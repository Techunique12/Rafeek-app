class ProgressStatisticsModel {
  final String weightUnit;
  final double currentWeight;
  final double startWeight;
  final double totalWeightLost;
  final double bmi;
  final double bodyFatPercent;
  final int weeklyCommitmentPercent;
  final int averageCalories;
  final int dailyCalorieGoal;
  final String weightChartRange;
  final List<WeightChartModel> weightChart;
  final List<WeeklyStatisticsModel> week;

  const ProgressStatisticsModel({
    required this.weightUnit,
    required this.currentWeight,
    required this.startWeight,
    required this.totalWeightLost,
    required this.bmi,
    required this.bodyFatPercent,
    required this.weeklyCommitmentPercent,
    required this.averageCalories,
    required this.dailyCalorieGoal,
    required this.weightChartRange,
    required this.weightChart,
    required this.week,
  });

  factory ProgressStatisticsModel.fromJson(Map<String, dynamic> json) {
    return ProgressStatisticsModel(
      weightUnit: json['weight_unit'] as String? ?? 'kg',

      currentWeight: (json['current_weight'] as num?)?.toDouble() ?? 0.0,

      startWeight: (json['start_weight'] as num?)?.toDouble() ?? 0.0,

      totalWeightLost: (json['total_weight_lost'] as num?)?.toDouble() ?? 0.0,

      bmi: (json['bmi'] as num?)?.toDouble() ?? 0.0,

      bodyFatPercent: (json['body_fat_percent'] as num?)?.toDouble() ?? 0.0,

      weeklyCommitmentPercent:
          (json['weekly_commitment_percent'] as num?)?.toInt() ?? 0,

      averageCalories: (json['average_calories'] as num?)?.toInt() ?? 0,

      dailyCalorieGoal: (json['daily_calorie_goal'] as num?)?.toInt() ?? 0,

      weightChartRange: json['weight_chart_range'] as String? ?? 'week',

      weightChart: _parseList(json['weight_chart'], WeightChartModel.fromJson),

      week: _parseList(json['week'], WeeklyStatisticsModel.fromJson),
    );
  }

  static List<T> _parseList<T>(
    dynamic value,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (value is! List) return [];

    return value
        .whereType<Map>()
        .map((item) => fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }
}

class WeightChartModel {
  final String date;
  final double weight;

  const WeightChartModel({required this.date, required this.weight});

  factory WeightChartModel.fromJson(Map<String, dynamic> json) {
    return WeightChartModel(
      date: json['date'] as String? ?? '',
      weight: (json['weight'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class WeeklyStatisticsModel {
  final String date;
  final String day;
  final int? calories;
  final bool committed;

  const WeeklyStatisticsModel({
    required this.date,
    required this.day,
    required this.calories,
    required this.committed,
  });

  factory WeeklyStatisticsModel.fromJson(Map<String, dynamic> json) {
    return WeeklyStatisticsModel(
      date: json['date'] as String? ?? '',
      day: json['day'] as String? ?? '',
      calories: (json['calories'] as num?)?.toInt(),
      committed: json['committed'] as bool? ?? false,
    );
  }
}
