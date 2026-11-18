class FoodsResponseModel {
  final int currentPage;
  final List<FoodModel> data;
  final int lastPage;
  final int perPage;
  final int total;
  final String nextPageUrl;
  final String prevPageUrl;

  const FoodsResponseModel({
    required this.currentPage,
    required this.data,
    required this.lastPage,
    required this.perPage,
    required this.total,
    this.nextPageUrl = '',
    this.prevPageUrl = '',
  });

  factory FoodsResponseModel.fromJson(Map<String, dynamic> json) {
    return FoodsResponseModel(
      currentPage: json['current_page'] ?? 1,
      data: (json['data'] as List<dynamic>? ?? [])
          .map((item) => FoodModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      lastPage: json['last_page'] ?? 1,
      perPage: json['per_page'] ?? 0,
      total: json['total'] ?? 0,
      nextPageUrl: json['next_page_url'] ?? '',
      prevPageUrl: json['prev_page_url'] ?? '',
    );
  }
}

class FoodModel {
  final int id;
  final String name;
  final String unit;
  final int? servingGrams;
  final num calories;
  final num protein;
  final num carbs;
  final num fat;
  final bool isCustom;
  final num percentOfRemaining;

  const FoodModel({
    required this.id,
    required this.name,
    this.unit = '',
    this.servingGrams,
    this.calories = 0,
    this.protein = 0,
    this.carbs = 0,
    this.fat = 0,
    this.isCustom = false,
    this.percentOfRemaining = 0,
  });

  factory FoodModel.fromJson(Map<String, dynamic> json) {
    return FoodModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      unit: json['unit'] ?? '',
      servingGrams: json['serving_grams'] as int?,
      calories: json['calories'] ?? 0,
      protein: json['protein'] ?? 0,
      carbs: json['carbs'] ?? 0,
      fat: json['fat'] ?? 0,
      isCustom: json['is_custom'] ?? false,
      percentOfRemaining: json['percent_of_remaining'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'unit': unit,
      'serving_grams': servingGrams,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'is_custom': isCustom,
      'percent_of_remaining': percentOfRemaining,
    };
  }
}
