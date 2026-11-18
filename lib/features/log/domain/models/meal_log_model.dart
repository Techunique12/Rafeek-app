class MealLogModel {
  final String? date;
  final int? totalCalories;
  final Map<String, MealModel>? meals;

  MealLogModel({this.date, this.meals, this.totalCalories});

  factory MealLogModel.fromJson(Map<String, dynamic> json) {
    final mealsJson = json['meals'] as Map<String, dynamic>?;

    return MealLogModel(
      date: json['date'] as String?,
      totalCalories: (json['total_calories'] as num?)?.toInt(),
      meals: mealsJson?.map(
        (key, value) => MapEntry(
          key,
          MealModel.fromJson(Map<String, dynamic>.from(value as Map)),
        ),
      ),
    );
  }
}

class MealModel {
  final String? label;
  final int? calories;
  final List<MealItemModel>? items;

  MealModel({this.label, this.calories, this.items});

  factory MealModel.fromJson(Map<String, dynamic> json) {
    return MealModel(
      label: json['label'] as String?,
      calories: (json['calories'] as num?)?.toInt(),
      items: (json['items'] as List<dynamic>?)
          ?.map(
            (item) =>
                MealItemModel.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList(),
    );
  }
}

class MealItemModel {
  final int? id;
  final String? mealType;
  final int? foodId;
  final String? name;
  final double? quantity;
  final int? calories;
  final double? protein;
  final double? carbs;
  final double? fat;

  MealItemModel({
    this.id,
    this.mealType,
    this.foodId,
    this.name,
    this.quantity,
    this.calories,
    this.protein,
    this.carbs,
    this.fat,
  });

  factory MealItemModel.fromJson(Map<String, dynamic> json) {
    return MealItemModel(
      id: (json['id'] as num?)?.toInt(),
      mealType: json['meal_type'] as String?,
      foodId: (json['food_id'] as num?)?.toInt(),
      name: json['name'] as String?,
      quantity: (json['quantity'] as num?)?.toDouble(),
      calories: (json['calories'] as num?)?.toInt(),
      protein: (json['protein'] as num?)?.toDouble(),
      carbs: (json['carbs'] as num?)?.toDouble(),
      fat: (json['fat'] as num?)?.toDouble(),
    );
  }
}

class AddMealItemModel {
  final int foodId;
  final double quantity;
  final String quantityType;

  const AddMealItemModel({
    required this.foodId,
    required this.quantity,
    required this.quantityType,
  });

  Map<String, dynamic> toJson() {
    return {'food_id': foodId, quantityType: quantity};
  }
}
