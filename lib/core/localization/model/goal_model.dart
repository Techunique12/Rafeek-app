import 'package:rafeek_app/util/images.dart';

class GoalModel {
  final String id;
  final String name;
  final String icon;

  const GoalModel({required this.id, required this.name, required this.icon});

  factory GoalModel.fromJson(Map<String, dynamic> json) {
    final id = json['key'] as String;

    return GoalModel(id: id, name: json['label'] as String, icon: _getIcon(id));
  }

  static String _getIcon(String id) {
    switch (id) {
      case 'build_muscle':
        return Images.buildMuscle;

      case 'lose_weight':
        return Images.loseWeight;

      case 'maintain_weight':
        return Images.maintainWeight;

      case 'improve_health':
        return Images.improveGeneralHealth;

      default:
        return '';
    }
  }
}
