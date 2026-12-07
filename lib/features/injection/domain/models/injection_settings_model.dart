class InjectionSettingsModel {
  final bool enabled;
  final String injectionName;
  final String injectionNameLabel;
  final InjectionInfoModel? injection;

  const InjectionSettingsModel({
    required this.enabled,
    required this.injectionName,
    required this.injectionNameLabel,
    this.injection,
  });

  factory InjectionSettingsModel.fromJson(Map<String, dynamic> json) {
    return InjectionSettingsModel(
      enabled: json['enabled'] as bool? ?? false,
      injectionName: json['injection_name'] as String? ?? '',
      injectionNameLabel: json['injection_name_label'] as String? ?? '',
      injection: json['injection'] is Map
          ? InjectionInfoModel.fromJson(
              Map<String, dynamic>.from(json['injection']),
            )
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'enabled': enabled,
      'injection_name': injectionName,
      'injection_name_label': injectionNameLabel,
      'injection': injection?.toJson(),
    };
  }

  InjectionSettingsModel copyWith({
    bool? enabled,
    String? injectionName,
    String? injectionNameLabel,
    InjectionInfoModel? injection,
  }) {
    return InjectionSettingsModel(
      enabled: enabled ?? this.enabled,
      injectionName: injectionName ?? this.injectionName,
      injectionNameLabel: injectionNameLabel ?? this.injectionNameLabel,
      injection: injection ?? this.injection,
    );
  }
}

class InjectionInfoModel {
  final String key;
  final String label;
  final String activeIngredient;
  final String frequency;
  final String frequencyLabel;
  final List<double> doses;
  final String unit;

  const InjectionInfoModel({
    required this.key,
    required this.label,
    required this.activeIngredient,
    required this.frequency,
    required this.frequencyLabel,
    required this.doses,
    required this.unit,
  });

  factory InjectionInfoModel.fromJson(Map<String, dynamic> json) {
    return InjectionInfoModel(
      key: json['key'] as String? ?? '',
      label: json['label'] as String? ?? '',
      activeIngredient: json['active_ingredient'] as String? ?? '',
      frequency: json['frequency'] as String? ?? '',
      frequencyLabel: json['frequency_label'] as String? ?? '',
      doses: (json['doses'] as List<dynamic>? ?? [])
          .map((dose) => (dose as num).toDouble())
          .toList(),
      unit: json['unit'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'key': key,
      'label': label,
      'active_ingredient': activeIngredient,
      'frequency': frequency,
      'frequency_label': frequencyLabel,
      'doses': doses,
      'unit': unit,
    };
  }

  bool get isDaily => frequency == 'daily';

  bool get isWeekly => frequency == 'weekly';
}
