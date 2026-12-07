import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:rafeek_app/core/app_options/domain/models/options_types_model.dart';
import 'package:rafeek_app/core/app_options/domain/reopsitories/app_options_repository_interface.dart';
import 'package:rafeek_app/core/localization/model/goal_model.dart';

class AppOptionsController extends GetxController {
  final AppOptionsRepositoryInterface appOptionsRepository;

  AppOptionsController({required this.appOptionsRepository});

  final List<OptionsTypesModel> _injectionNames = [];
  List<OptionsTypesModel> get injectionNames => _injectionNames;

  final List<OptionsTypesModel> _activityLevels = [];
  List<OptionsTypesModel> get activityLevels => _activityLevels;

  final List<GoalModel> _goals = [];
  List<GoalModel> get goals => _goals;

  bool isLoading = false;
  bool hasLoaded = false;
  bool hasError = false;

  Future<void> getOptionsTypes({bool forceRefresh = false}) async {
    if (isLoading) return;
    if (hasLoaded && !forceRefresh) return;

    isLoading = true;
    hasError = false;
    update();

    try {
      final Response response = await appOptionsRepository.getOptionsTypes();

      if (response.statusCode != 200 || response.body is! Map) {
        throw Exception('Failed to load options');
      }

      final data = Map<String, dynamic>.from(response.body);

      final newInjectionNames = (data['injection_names'] as List? ?? [])
          .map((e) => OptionsTypesModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      final newActivityLevels = (data['activity_levels'] as List? ?? [])
          .map((e) => OptionsTypesModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      final newGoals = (data['goals'] as List? ?? [])
          .map((e) => GoalModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      _injectionNames
        ..clear()
        ..addAll(newInjectionNames);

      _activityLevels
        ..clear()
        ..addAll(newActivityLevels);

      _goals
        ..clear()
        ..addAll(newGoals);

      hasLoaded = true;
      hasError = false;
    } catch (e) {
      debugPrint('Error getting options: $e');

      hasError = true;
      hasLoaded = false;
    } finally {
      isLoading = false;
      update();
    }
  }

  void resetLoaded() {
    hasLoaded = false;
    hasError = false;
  }
}
