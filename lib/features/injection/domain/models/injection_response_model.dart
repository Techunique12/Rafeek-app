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
      status: json['status'] is Map<String, dynamic>
          ? InjectionStatusModel.fromJson(
              json['status'] as Map<String, dynamic>,
            )
          : null,
      currentPage: (json['current_page'] as num?)?.toInt() ?? 1,
      data: (json['data'] as List? ?? [])
          .map(
            (item) =>
                InjectionRecordModel.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
      firstPageUrl: json['first_page_url'] as String?,
      from: (json['from'] as num?)?.toInt(),
      lastPage: (json['last_page'] as num?)?.toInt() ?? 1,
      lastPageUrl: json['last_page_url'] as String?,
      links: (json['links'] as List? ?? [])
          .map(
            (item) => InjectionPageLink.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
      nextPageUrl: json['next_page_url'] as String?,
      path: json['path'] as String?,
      perPage: (json['per_page'] as num?)?.toInt() ?? 20,
      prevPageUrl: json['prev_page_url'] as String?,
      to: (json['to'] as num?)?.toInt(),
      total: (json['total'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status?.toJson(),
      'current_page': currentPage,
      'data': data.map((item) => item.toJson()).toList(),
      'first_page_url': firstPageUrl,
      'from': from,
      'last_page': lastPage,
      'last_page_url': lastPageUrl,
      'links': links.map((item) => item.toJson()).toList(),
      'next_page_url': nextPageUrl,
      'path': path,
      'per_page': perPage,
      'prev_page_url': prevPageUrl,
      'to': to,
      'total': total,
    };
  }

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
      lastTakenAt: json['last_taken_at'] != null
          ? DateTime.tryParse(json['last_taken_at'].toString())
          : null,
      lastDose: (json['last_dose'] as num?)?.toDouble(),
      takenOnDate: json['taken_on_date'] as bool? ?? false,
      nextDoseDate: json['next_dose_date'] != null
          ? DateTime.tryParse(json['next_dose_date'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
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
  }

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
  final DateTime? takenAt;

  const InjectionRecordModel({
    required this.id,
    required this.dose,
    this.takenAt,
  });

  factory InjectionRecordModel.fromJson(Map<String, dynamic> json) {
    return InjectionRecordModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      dose: (json['dose'] as num?)?.toDouble() ?? 0.0,
      takenAt: json['taken_at'] != null
          ? DateTime.tryParse(json['taken_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'dose': dose, 'taken_at': takenAt?.toIso8601String()};
  }

  InjectionRecordModel copyWith({int? id, double? dose, DateTime? takenAt}) {
    return InjectionRecordModel(
      id: id ?? this.id,
      dose: dose ?? this.dose,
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
      url: json['url'] as String?,
      label: json['label']?.toString() ?? '',
      page: (json['page'] as num?)?.toInt(),
      active: json['active'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {'url': url, 'label': label, 'page': page, 'active': active};
  }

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
