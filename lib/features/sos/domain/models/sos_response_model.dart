class SosResponseModel {
  final int id;
  final SosResponseFeelingModel feeling;
  final int snackCalories;
  final List<SosSuggestionModel> suggestions;

  const SosResponseModel({
    required this.id,
    required this.feeling,
    required this.snackCalories,
    required this.suggestions,
  });

  factory SosResponseModel.fromJson(Map<String, dynamic> json) {
    return SosResponseModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      feeling: SosResponseFeelingModel.fromJson(
        json['feeling'] as Map<String, dynamic>? ?? {},
      ),
      snackCalories: (json['snack_calories'] as num?)?.toInt() ?? 0,
      suggestions:
          (json['suggestions'] as List<dynamic>?)
              ?.map(
                (item) =>
                    SosSuggestionModel.fromJson(item as Map<String, dynamic>),
              )
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'feeling': feeling.toJson(),
      'snack_calories': snackCalories,
      'suggestions': suggestions.map((item) => item.toJson()).toList(),
    };
  }
}

class SosResponseFeelingModel {
  final String key;
  final String label;

  const SosResponseFeelingModel({required this.key, required this.label});

  factory SosResponseFeelingModel.fromJson(Map<String, dynamic> json) {
    return SosResponseFeelingModel(
      key: json['key']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'key': key, 'label': label};
  }
}

class SosSuggestionModel {
  final String text;
  final String? action;

  const SosSuggestionModel({required this.text, this.action});

  factory SosSuggestionModel.fromJson(Map<String, dynamic> json) {
    return SosSuggestionModel(
      text: json['text']?.toString() ?? '',
      action: json['action']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'text': text, 'action': action};
  }
}
