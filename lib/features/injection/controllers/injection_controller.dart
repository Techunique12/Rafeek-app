import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/core/extension/date_time_extinsion.dart';
import 'package:rafeek_app/features/dashboard/controllers/dashboard_controller.dart';

import 'package:rafeek_app/features/injection/domain/models/injection_response_model.dart';
import 'package:rafeek_app/features/injection/domain/repositories/injection_repository_interface.dart';

class InjectionController extends GetxController {
  final InjectionRepositoryInterface injectionRepository;

  InjectionController({required this.injectionRepository});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isLoadingMore = false;
  bool get isLoadingMore => _isLoadingMore;

  bool _isLoadingSave = false;
  bool get isLoadingSave => _isLoadingSave;

  InjectionResponseModel? _injection;
  InjectionResponseModel? get injection => _injection;

  List<InjectionRecordModel> get history => _injection?.data ?? [];

  double get lastDose => history.isNotEmpty ? history.first.dose : 0;

  int get currentPage => _injection?.currentPage ?? 0;

  int get lastPage => _injection?.lastPage ?? 1;

  bool get hasMore =>
      _injection != null &&
      currentPage < lastPage &&
      _injection!.nextPageUrl != null;

  bool get injectionTakenToday =>
      history.isNotEmpty &&
      history.first.takenAt?.isSameDate(DateTime.now()) == true;

  /// Load or refresh the first page.
  Future<void> getInjectionHistory() async {
    if (_isLoading || _isLoadingMore) return;

    _isLoading = true;
    update();

    try {
      final response = await injectionRepository.getInjectionHistory(page: 1);

      if (response.statusCode == 200 && response.body != null) {
        _injection = InjectionResponseModel.fromJson(
          Map<String, dynamic>.from(response.body),
        );
      } else {
        debugPrint('Error getting injection history: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error getting injection history: $e');
    } finally {
      _isLoading = false;
      update();
    }
  }

  /// Load the next page and append records without duplicates.
  Future<void> loadMoreInjectionHistory() async {
    if (_isLoading || _isLoadingMore || !hasMore) return;

    _isLoadingMore = true;
    update();

    try {
      final response = await injectionRepository.getInjectionHistory(
        page: currentPage + 1,
      );

      if (response.statusCode == 200 && response.body != null) {
        final newPage = InjectionResponseModel.fromJson(
          Map<String, dynamic>.from(response.body),
        );

        final existingItems = history;
        final existingIds = existingItems.map((item) => item.id).toSet();

        final newItems = newPage.data
            .where((item) => existingIds.add(item.id))
            .toList();

        _injection = newPage.copyWith(data: [...existingItems, ...newItems]);
      } else {
        debugPrint('Error loading more injections: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error loading more injections: $e');
    } finally {
      _isLoadingMore = false;
      update();
    }
  }

  /// Save a dose
  Future<void> saveDose({required double dose}) async {
    if (_isLoadingSave || _isLoading || _isLoadingMore) return;

    _isLoadingSave = true;
    update();

    try {
      final response = await injectionRepository.saveDose(dose);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final dashboardController = Get.find<DashboardController>();

        dashboardController.updateInjection(
          dose: dose,
          lastTakenAt: DateTime.now(),
        );
      } else {
        debugPrint('Error saving dose: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error saving dose: $e');
    } finally {
      _isLoadingSave = false;
      update();
    }
  }
}
