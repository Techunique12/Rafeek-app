class SosFeelingsResponseModel {
  final List<SosFeelingModel> feelings;

  const SosFeelingsResponseModel({required this.feelings});

  factory SosFeelingsResponseModel.fromJson(Map<String, dynamic> json) {
    return SosFeelingsResponseModel(
      feelings:
          (json['feelings'] as List<dynamic>?)
              ?.map(
                (item) =>
                    SosFeelingModel.fromJson(item as Map<String, dynamic>),
              )
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {'feelings': feelings.map((item) => item.toJson()).toList()};
  }
}

class SosFeelingModel {
  final String key;
  final String label;

  const SosFeelingModel({required this.key, required this.label});

  factory SosFeelingModel.fromJson(Map<String, dynamic> json) {
    return SosFeelingModel(
      key: json['key']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'key': key, 'label': label};
  }
}
