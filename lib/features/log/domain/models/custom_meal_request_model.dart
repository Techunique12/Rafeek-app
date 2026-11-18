class CustomMealRequestModel {
  final String name;
  final int? protein;
  final int? carbs;
  final int? fat;

  const CustomMealRequestModel({
    required this.name,
    this.protein,
    this.carbs,
    this.fat,
  });

  Map<String, dynamic> toJson() {
    return {'name': name, 'protein': protein, 'carbs': carbs, 'fat': fat};
  }
}
