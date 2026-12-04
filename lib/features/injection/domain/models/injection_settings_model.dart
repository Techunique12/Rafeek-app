class InjectionSettingsModel {
  final bool enabled;
  final String injectionName;
  final String injectionNameLabel;

  const InjectionSettingsModel({
    required this.enabled,
    required this.injectionName,
    required this.injectionNameLabel,
  });

  factory InjectionSettingsModel.fromJson(Map<String, dynamic> json) {
    return InjectionSettingsModel(
      enabled: json['enabled'] as bool? ?? false,
      injectionName: json['injection_name'] as String? ?? '',
      injectionNameLabel: json['injection_name_label'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'enabled': enabled,
      'injection_name': injectionName,
      'injection_name_label': injectionNameLabel,
    };
  }

  InjectionSettingsModel copyWith({
    bool? enabled,
    String? injectionName,
    String? injectionNameLabel,
  }) {
    return InjectionSettingsModel(
      enabled: enabled ?? this.enabled,
      injectionName: injectionName ?? this.injectionName,
      injectionNameLabel: injectionNameLabel ?? this.injectionNameLabel,
    );
  }
}
