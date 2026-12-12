class InjectionResponseModel {
  final InjectionStatusModel? status;
  final int currentPage;
  final List<InjectionRecordModel> data;
  final String? firstPageUrl;
  final int? from;
  final int lastPage;
  final String? lastPageUrl;
  final List<InjectionPageLink> links;
  final String? nextPageUrl;
  final String? path;
  final int perPage;
  final String? prevPageUrl;
  final int? to;
  final int total;

  const InjectionResponseModel({
    this.status,
    required this.currentPage,
    required this.data,
    this.firstPageUrl,
    this.from,
    required this.lastPage,
    this.lastPageUrl,
    required this.links,
    this.nextPageUrl,
    this.path,
    required this.perPage,
    this.prevPageUrl,
    this.to,
    required this.total,
  });

  factory InjectionResponseModel.fromJson(Map<String, dynamic> json) {
    return InjectionResponseModel(
      status: json['status'] is Map
          ? InjectionStatusModel.fromJson(
              Map<String, dynamic>.from(json['status']),
            )
          : null,
      currentPage: (json['current_page'] as num?)?.toInt() ?? 1,
      data: (json['data'] as List? ?? [])
          .whereType<Map>()
          .map(
            (item) =>
                InjectionRecordModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(),
      firstPageUrl: json['first_page_url']?.toString(),
      from: (json['from'] as num?)?.toInt(),
      lastPage: (json['last_page'] as num?)?.toInt() ?? 1,
      lastPageUrl: json['last_page_url']?.toString(),
      links: (json['links'] as List? ?? [])
          .whereType<Map>()
          .map(
            (item) =>
                InjectionPageLink.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList(),
      nextPageUrl: json['next_page_url']?.toString(),
      path: json['path']?.toString(),
      perPage: (json['per_page'] as num?)?.toInt() ?? 20,
      prevPageUrl: json['prev_page_url']?.toString(),
      to: (json['to'] as num?)?.toInt(),
      total: (json['total'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'status': status?.toJson(),
    'current_page': currentPage,
    'data': data.map((e) => e.toJson()).toList(),
    'first_page_url': firstPageUrl,
    'from': from,
    'last_page': lastPage,
    'last_page_url': lastPageUrl,
    'links': links.map((e) => e.toJson()).toList(),
    'next_page_url': nextPageUrl,
    'path': path,
    'per_page': perPage,
    'prev_page_url': prevPageUrl,
    'to': to,
    'total': total,
  };

  InjectionResponseModel copyWith({
    InjectionStatusModel? status,
    int? currentPage,
    List<InjectionRecordModel>? data,
    String? firstPageUrl,
    int? from,
    int? lastPage,
    String? lastPageUrl,
    List<InjectionPageLink>? links,
    String? nextPageUrl,
    String? path,
    int? perPage,
    String? prevPageUrl,
    int? to,
    int? total,
  }) {
    return InjectionResponseModel(
      status: status ?? this.status,
      currentPage: currentPage ?? this.currentPage,
      data: data ?? this.data,
      firstPageUrl: firstPageUrl ?? this.firstPageUrl,
      from: from ?? this.from,
      lastPage: lastPage ?? this.lastPage,
      lastPageUrl: lastPageUrl ?? this.lastPageUrl,
      links: links ?? this.links,
      nextPageUrl: nextPageUrl ?? this.nextPageUrl,
      path: path ?? this.path,
      perPage: perPage ?? this.perPage,
      prevPageUrl: prevPageUrl ?? this.prevPageUrl,
      to: to ?? this.to,
      total: total ?? this.total,
    );
  }
}

class InjectionStatusModel {
  final bool usesWeightLossInjections;
  final String injectionName;
  final String injectionNameLabel;
  final String activeIngredient;
  final String frequency;
  final String frequencyLabel;
  final DateTime? lastTakenAt;
  final double? lastDose;
  final bool takenOnDate;
  final DateTime? nextDoseDate;

  const InjectionStatusModel({
    required this.usesWeightLossInjections,
    required this.injectionName,
    required this.injectionNameLabel,
    required this.activeIngredient,
    required this.frequency,
    required this.frequencyLabel,
    this.lastTakenAt,
    this.lastDose,
    required this.takenOnDate,
    this.nextDoseDate,
  });

  factory InjectionStatusModel.fromJson(Map<String, dynamic> json) {
    return InjectionStatusModel(
      usesWeightLossInjections:
          json['uses_weight_loss_injections'] as bool? ?? false,
      injectionName: json['injection_name']?.toString() ?? '',
      injectionNameLabel: json['injection_name_label']?.toString() ?? '',
      activeIngredient: json['active_ingredient']?.toString() ?? '',
      frequency: json['frequency']?.toString() ?? '',
      frequencyLabel: json['frequency_label']?.toString() ?? '',
      lastTakenAt: _parseDate(json['last_taken_at']),
      lastDose: (json['last_dose'] as num?)?.toDouble(),
      takenOnDate: json['taken_on_date'] as bool? ?? false,
      nextDoseDate: _parseDate(json['next_dose_date']),
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  Map<String, dynamic> toJson() => {
    'uses_weight_loss_injections': usesWeightLossInjections,
    'injection_name': injectionName,
    'injection_name_label': injectionNameLabel,
    'active_ingredient': activeIngredient,
    'frequency': frequency,
    'frequency_label': frequencyLabel,
    'last_taken_at': lastTakenAt?.toIso8601String(),
    'last_dose': lastDose,
    'taken_on_date': takenOnDate,
    'next_dose_date': nextDoseDate == null
        ? null
        : '${nextDoseDate!.year.toString().padLeft(4, '0')}-'
              '${nextDoseDate!.month.toString().padLeft(2, '0')}-'
              '${nextDoseDate!.day.toString().padLeft(2, '0')}',
  };

  InjectionStatusModel copyWith({
    bool? usesWeightLossInjections,
    String? injectionName,
    String? injectionNameLabel,
    String? activeIngredient,
    String? frequency,
    String? frequencyLabel,
    DateTime? lastTakenAt,
    double? lastDose,
    bool? takenOnDate,
    DateTime? nextDoseDate,
  }) {
    return InjectionStatusModel(
      usesWeightLossInjections:
          usesWeightLossInjections ?? this.usesWeightLossInjections,
      injectionName: injectionName ?? this.injectionName,
      injectionNameLabel: injectionNameLabel ?? this.injectionNameLabel,
      activeIngredient: activeIngredient ?? this.activeIngredient,
      frequency: frequency ?? this.frequency,
      frequencyLabel: frequencyLabel ?? this.frequencyLabel,
      lastTakenAt: lastTakenAt ?? this.lastTakenAt,
      lastDose: lastDose ?? this.lastDose,
      takenOnDate: takenOnDate ?? this.takenOnDate,
      nextDoseDate: nextDoseDate ?? this.nextDoseDate,
    );
  }
}

class InjectionRecordModel {
  final int id;
  final double dose;
  final String name;
  final String nameLabel;
  final DateTime? takenAt;

  const InjectionRecordModel({
    required this.id,
    required this.dose,
    this.name = '',
    this.nameLabel = '',
    this.takenAt,
  });

  factory InjectionRecordModel.fromJson(Map<String, dynamic> json) {
    return InjectionRecordModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      dose: (json['dose'] as num?)?.toDouble() ?? 0.0,
      name: json['name']?.toString() ?? '',
      nameLabel: json['name_label']?.toString() ?? '',
      takenAt: json['taken_at'] != null
          ? DateTime.tryParse(json['taken_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'dose': dose,
    'name': name,
    'name_label': nameLabel,
    'taken_at': takenAt?.toIso8601String(),
  };

  InjectionRecordModel copyWith({
    int? id,
    double? dose,
    String? name,
    String? nameLabel,
    DateTime? takenAt,
  }) {
    return InjectionRecordModel(
      id: id ?? this.id,
      dose: dose ?? this.dose,
      name: name ?? this.name,
      nameLabel: nameLabel ?? this.nameLabel,
      takenAt: takenAt ?? this.takenAt,
    );
  }
}

class InjectionPageLink {
  final String? url;
  final String label;
  final int? page;
  final bool active;

  const InjectionPageLink({
    this.url,
    required this.label,
    this.page,
    required this.active,
  });

  factory InjectionPageLink.fromJson(Map<String, dynamic> json) {
    return InjectionPageLink(
      url: json['url']?.toString(),
      label: json['label']?.toString() ?? '',
      page: (json['page'] as num?)?.toInt(),
      active: json['active'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'url': url,
    'label': label,
    'page': page,
    'active': active,
  };

  InjectionPageLink copyWith({
    String? url,
    String? label,
    int? page,
    bool? active,
  }) {
    return InjectionPageLink(
      url: url ?? this.url,
      label: label ?? this.label,
      page: page ?? this.page,
      active: active ?? this.active,
    );
  }
}
