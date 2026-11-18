import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:rafeek_app/core/app_options/domain/models/options_types_model.dart';
import 'package:rafeek_app/core/app_options/domain/reopsitories/app_options_repository_interface.dart';
import 'package:rafeek_app/core/localization/model/goal_model.dart';

class AppOptionsController extends GetxController {
  final AppOptionsRepositoryInterface appOptionsRepository;

  AppOptionsController({required this.appOptionsRepository});

  final List<OptionsTypesModel> _systemTypes = [];
  List<OptionsTypesModel> get systemTypes => _systemTypes;

  final List<OptionsTypesModel> _activityLevels = [];
  List<OptionsTypesModel> get activityLevels => _activityLevels;

  final List<GoalModel> _goals = [];
  List<GoalModel> get goals => _goals;

  bool isLoading = false;

  @override
  void onInit() {
    super.onInit();
    getOptionsTypes();
  }

  Future<void> getOptionsTypes() async {
    if (isLoading) return;

    isLoading = true;
    update();

    try {
      final Response response = await appOptionsRepository.getOptionsTypes();

      if (response.statusCode != 200 || response.body is! Map) {
        return;
      }

      final data = Map<String, dynamic>.from(response.body);

      final newSystemTypes = (data['system_types'] as List? ?? [])
          .map((e) => OptionsTypesModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      final newActivityLevels = (data['activity_levels'] as List? ?? [])
          .map((e) => OptionsTypesModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      final newGoals = (data['goals'] as List? ?? [])
          .map((e) => GoalModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      _systemTypes
        ..clear()
        ..addAll(newSystemTypes);

      _activityLevels
        ..clear()
        ..addAll(newActivityLevels);

      _goals
        ..clear()
        ..addAll(newGoals);
    } catch (e, stackTrace) {
      debugPrint('Error getting options: $e');
      debugPrint('$stackTrace');
    } finally {
      isLoading = false;
      update();
    }
  }
}
