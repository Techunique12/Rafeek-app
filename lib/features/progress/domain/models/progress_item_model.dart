class ProgressItemModel {
  final String value;
  final String title;
  final String? unit;
  final String? image;

  const ProgressItemModel({
    required this.value,
    required this.title,
    this.unit,
    this.image,
  });
}
