class DashboardSummaryModel {
  final String date;
  final CaloriesModel calories;
  final MacrosModel macros;
  final HomeUserModel user;
  final HomePlanModel plan;
  final List<MealModel> meals;
  final WaterModel water;
  final InjectionModel injection;

  const DashboardSummaryModel({
    required this.date,
    required this.calories,
    required this.macros,
    required this.user,
    required this.plan,
    required this.meals,
    required this.water,
    required this.injection,
  });

  factory DashboardSummaryModel.fromJson(Map<String, dynamic> json) {
    return DashboardSummaryModel(
      date: json['date'] ?? '',
      calories: CaloriesModel.fromJson(json['calories'] ?? {}),
      macros: MacrosModel.fromJson(json['macros'] ?? {}),
      user: HomeUserModel.fromJson(json['user'] ?? {}),
      plan: HomePlanModel.fromJson(json['plan'] ?? {}),
      meals: (json['meals'] as List? ?? [])
          .map((e) => MealModel.fromJson(e))
          .toList(),
      water: WaterModel.fromJson(json['water'] ?? {}),
      injection: InjectionModel.fromJson(json['injection'] ?? {}),
    );
  }
  DashboardSummaryModel copyWith({
    String? date,
    CaloriesModel? calories,
    MacrosModel? macros,
    HomeUserModel? user,
    HomePlanModel? plan,
    List<MealModel>? meals,
    WaterModel? water,
    InjectionModel? injection,
  }) {
    return DashboardSummaryModel(
      date: date ?? this.date,
      calories: calories ?? this.calories,
      macros: macros ?? this.macros,
      user: user ?? this.user,
      plan: plan ?? this.plan,
      meals: meals ?? this.meals,
      water: water ?? this.water,
      injection: injection ?? this.injection,
    );
  }
}

class CaloriesModel {
  final int goal;
  final int consumed;
  final int remaining;

  const CaloriesModel({
    required this.goal,
    required this.consumed,
    required this.remaining,
  });

  factory CaloriesModel.fromJson(Map<String, dynamic> json) {
    return CaloriesModel(
      goal: (json['goal'] as num?)?.toInt() ?? 0,
      consumed: (json['consumed'] as num?)?.toInt() ?? 0,
      remaining: (json['remaining'] as num?)?.toInt() ?? 0,
    );
  }

  CaloriesModel copyWith({int? goal, int? consumed, int? remaining}) {
    return CaloriesModel(
      goal: goal ?? this.goal,
      consumed: consumed ?? this.consumed,
      remaining: remaining ?? this.remaining,
    );
  }
}

class MacrosModel {
  final MacroItemModel protein;
  final MacroItemModel carbs;
  final MacroItemModel fat;

  const MacrosModel({
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  factory MacrosModel.fromJson(Map<String, dynamic> json) {
    return MacrosModel(
      protein: MacroItemModel.fromJson(json['protein'] ?? {}),
      carbs: MacroItemModel.fromJson(json['carbs'] ?? {}),
      fat: MacroItemModel.fromJson(json['fat'] ?? {}),
    );
  }
}

class MacroItemModel {
  final int consumed;
  final int goal;

  const MacroItemModel({required this.consumed, required this.goal});

  factory MacroItemModel.fromJson(Map<String, dynamic> json) {
    return MacroItemModel(
      consumed: (json['consumed'] as num?)?.toInt() ?? 0,
      goal: (json['goal'] as num?)?.toInt() ?? 0,
    );
  }
}

class HomeUserModel {
  final String name;
  final bool isPremium;
  final int unreadNotifications;

  const HomeUserModel({
    required this.name,
    required this.isPremium,
    required this.unreadNotifications,
  });

  factory HomeUserModel.fromJson(Map<String, dynamic> json) {
    return HomeUserModel(
      name: json['name'] ?? '',
      isPremium: json['is_premium'] ?? false,
      unreadNotifications: (json['unread_notifications'] as num?)?.toInt() ?? 0,
    );
  }
  HomeUserModel copyWith({
    String? name,
    bool? isPremium,
    int? unreadNotifications,
  }) {
    return HomeUserModel(
      name: name ?? this.name,
      isPremium: isPremium ?? this.isPremium,
      unreadNotifications: unreadNotifications ?? this.unreadNotifications,
    );
  }
}

class HomePlanModel {
  final String systemType;
  final String systemTypeLabel;
  final int mealsLogged;
  final int mealsTotal;
  final double percent;

  const HomePlanModel({
    required this.systemType,
    required this.systemTypeLabel,
    required this.mealsLogged,
    required this.mealsTotal,
    required this.percent,
  });

  factory HomePlanModel.fromJson(Map<String, dynamic> json) {
    return HomePlanModel(
      systemType: json['system_type'] ?? '',
      systemTypeLabel: json['system_type_label'] ?? '',
      mealsLogged: (json['meals_logged'] as num?)?.toInt() ?? 0,
      mealsTotal: (json['meals_total'] as num?)?.toInt() ?? 0,
      percent: (json['percent'] as num?)?.toDouble() ?? 0,
    );
  }
}

class MealModel {
  final String mealType;
  final String label;
  final int calories;
  final int itemsCount;

  const MealModel({
    required this.mealType,
    required this.label,
    required this.calories,
    required this.itemsCount,
  });

  factory MealModel.fromJson(Map<String, dynamic> json) {
    return MealModel(
      mealType: json['meal_type'] ?? '',
      label: json['label'] ?? '',
      calories: (json['calories'] as num?)?.toInt() ?? 0,
      itemsCount: (json['items_count'] as num?)?.toInt() ?? 0,
    );
  }
}

class WaterModel {
  final int cups;
  final int goal;

  const WaterModel({required this.cups, required this.goal});

  factory WaterModel.fromJson(Map<String, dynamic> json) {
    return WaterModel(
      cups: (json['cups'] as num?)?.toInt() ?? 0,
      goal: (json['goal'] as num?)?.toInt() ?? 0,
    );
  }
  WaterModel copyWith({int? cups, int? goal}) {
    return WaterModel(cups: cups ?? this.cups, goal: goal ?? this.goal);
  }
}

class InjectionModel {
  final bool usesWeightLossInjections;
  final DateTime? lastTakenAt;
  final double? lastDose;
  final bool takenOnDate;

  const InjectionModel({
    required this.usesWeightLossInjections,
    this.lastTakenAt,
    this.lastDose,
    required this.takenOnDate,
  });

  factory InjectionModel.fromJson(Map<String, dynamic> json) {
    return InjectionModel(
      usesWeightLossInjections: json['uses_weight_loss_injections'] ?? false,
      lastTakenAt: json['last_taken_at'] != null
          ? DateTime.tryParse(json['last_taken_at'].toString())
          : null,
      lastDose: (json['last_dose'] as num?)?.toDouble(),
      takenOnDate: json['taken_on_date'] ?? false,
    );
  }

  InjectionModel copyWith({
    bool? usesWeightLossInjections,
    DateTime? lastTakenAt,
    double? lastDose,
    bool? takenOnDate,
  }) {
    return InjectionModel(
      usesWeightLossInjections:
          usesWeightLossInjections ?? this.usesWeightLossInjections,
      lastTakenAt: lastTakenAt ?? this.lastTakenAt,
      lastDose: lastDose ?? this.lastDose,
      takenOnDate: takenOnDate ?? this.takenOnDate,
    );
  }
}
