class InjectionResponseModel {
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
