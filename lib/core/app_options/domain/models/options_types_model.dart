class OptionsTypesModel {
  String key;
  String label;

  OptionsTypesModel({required this.key, required this.label});

  factory OptionsTypesModel.fromJson(Map<String, dynamic> data) {
    return OptionsTypesModel(key: data['key'], label: data['label']);
  }
}
