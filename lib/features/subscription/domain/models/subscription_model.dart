class SubscriptionModel {
  final bool isPremium;
  final String plan;
  final bool trialAvailable;
  final DateTime? trialEndsAt;
  final DateTime? premiumUntil;
  final List<SubscriptionPlanModel> plans;
  final List<SubscriptionFeatureModel> features;

  const SubscriptionModel({
    required this.isPremium,
    required this.plan,
    required this.trialAvailable,
    this.trialEndsAt,
    this.premiumUntil,
    required this.plans,
    required this.features,
  });

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionModel(
      isPremium: json['is_premium'] ?? false,
      plan: json['plan'] ?? 'free',
      trialAvailable: json['trial_available'] ?? false,
      trialEndsAt: json['trial_ends_at'] != null
          ? DateTime.tryParse(json['trial_ends_at'].toString())
          : null,
      premiumUntil: json['premium_until'] != null
          ? DateTime.tryParse(json['premium_until'].toString())
          : null,
      plans: (json['plans'] as List<dynamic>? ?? [])
          .map(
            (item) =>
                SubscriptionPlanModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(),
      features: (json['features'] as List<dynamic>? ?? [])
          .map(
            (item) => SubscriptionFeatureModel.fromJson(
              Map<String, dynamic>.from(item),
            ),
          )
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'is_premium': isPremium,
      'plan': plan,
      'trial_available': trialAvailable,
      'trial_ends_at': trialEndsAt?.toIso8601String(),
      'premium_until': premiumUntil?.toIso8601String(),
      'plans': plans.map((item) => item.toJson()).toList(),
      'features': features.map((item) => item.toJson()).toList(),
    };
  }
}

class SubscriptionPlanModel {
  final String key;
  final String label;
  final int months;

  const SubscriptionPlanModel({
    required this.key,
    required this.label,
    required this.months,
  });

  factory SubscriptionPlanModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionPlanModel(
      key: json['key'] ?? '',
      label: json['label'] ?? '',
      months: (json['months'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {'key': key, 'label': label, 'months': months};
  }
}

class SubscriptionFeatureModel {
  final String key;
  final String label;
  final bool isFree;

  const SubscriptionFeatureModel({
    required this.key,
    required this.label,
    required this.isFree,
  });

  factory SubscriptionFeatureModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionFeatureModel(
      key: json['key'] ?? '',
      label: json['label'] ?? '',
      isFree: json['free'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {'key': key, 'label': label, 'free': isFree};
  }
}
