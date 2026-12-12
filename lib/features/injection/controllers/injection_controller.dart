import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:rafeek_app/core/extension/date_time_extinsion.dart';
import 'package:rafeek_app/core/widgets/custom_snackbar_widget.dart';
import 'package:rafeek_app/features/dashboard/controllers/dashboard_controller.dart';
import 'package:rafeek_app/features/injection/domain/models/injection_response_model.dart';
import 'package:rafeek_app/features/injection/domain/models/injection_settings_model.dart';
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

  bool _isLoadingSettings = false;
  bool get isLoadingSettings => _isLoadingSettings;

  bool _isUpdatingSettings = false;
  bool get isUpdatingSettings => _isUpdatingSettings;

  InjectionResponseModel? _injection;
  InjectionResponseModel? get injection => _injection;

  bool _hasLoadedHistory = false;
  bool get hasLoadedHistory => _hasLoadedHistory;

  InjectionSettingsModel? _injectionSettings;
  InjectionSettingsModel? get injectionSettings => _injectionSettings;

  InjectionRecordModel? get todayInjection {
    for (final injection in history) {
      if (injection.takenAt?.isSameDate(DateTime.now()) == true) {
        return injection;
      }
    }

    return null;
  }

  final TextEditingController doseController = TextEditingController();

  List<InjectionRecordModel> get history => _injection?.data ?? [];

  int get currentPage => _injection?.currentPage ?? 0;

  int get lastPage => _injection?.lastPage ?? 1;

  bool get hasMore =>
      _injection != null &&
      currentPage < lastPage &&
      _injection!.nextPageUrl != null;

  double get lastDose => history.isNotEmpty ? history.first.dose : 0;

  bool get injectionTakenToday {
    return _injection?.status?.takenOnDate == true;
  }

  bool get canSaveDose =>
      _hasLoadedHistory &&
      !_isLoading &&
      !_isLoadingMore &&
      !_isLoadingSave &&
      !injectionTakenToday &&
      !_isLoadingSettings;

  Future<void> getInjectionHistory() async {
    if (_isLoading || _isLoadingMore || _isLoadingSave) return;

    _isLoading = true;
    update();

    try {
      final response = await injectionRepository.getInjectionHistory(page: 1);

      if (response.statusCode == 200 && response.body != null) {
        final result = InjectionResponseModel.fromJson(
          Map<String, dynamic>.from(response.body),
        );

        _injection = result;
        _hasLoadedHistory = true;

        doseController.text = history.isNotEmpty
            ? history.first.dose.toString()
            : '';
      } else {
        debugPrint('Error getting injection history: ${response.statusCode}');
      }
    } catch (e, stackTrace) {
      debugPrint('Error getting injection history: $e');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      _isLoading = false;
      update();
    }
  }

  Future<void> loadMoreInjectionHistory() async {
    if (!_hasLoadedHistory ||
        _isLoading ||
        _isLoadingMore ||
        _isLoadingSave ||
        !hasMore) {
      return;
    }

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

        // Prevent duplicate records
        final existingIds = history.map((item) => item.id).toSet();

        final newItems = newPage.data.where((item) {
          return existingIds.add(item.id);
        }).toList();

        // Append new records and preserve pagination metadata
        _injection = newPage.copyWith(data: [...history, ...newItems]);
      } else {
        debugPrint('Error loading more injections: ${response.statusCode}');
      }
    } catch (e, stackTrace) {
      debugPrint('Error loading more injections: $e');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      _isLoadingMore = false;
      update();
    }
  }

  Future<void> saveDose({required double dose}) async {
    if (!canSaveDose || _isLoadingSave) return;

    if (!dose.isFinite || dose <= 0) {
      debugPrint('Invalid injection dose: $dose');
      return;
    }

    _isLoadingSave = true;
    update();

    try {
      final response = await injectionRepository.saveDose(dose);

      final statusCode = response.statusCode ?? 0;

      if (statusCode >= 200 && statusCode < 300) {
        if (response.body is! Map) {
          debugPrint('Invalid save dose response: ${response.body}');
          return;
        }

        final responseBody = Map<String, dynamic>.from(response.body);

        // Parse the actual record returned by the server.
        final newRecord = InjectionRecordModel.fromJson(responseBody);

        // Parse the updated injection status.
        final statusJson = responseBody['status'];

        final updatedStatus = statusJson is Map
            ? InjectionStatusModel.fromJson(
                Map<String, dynamic>.from(statusJson),
              )
            : _injection?.status;

        // Update injection history and status.
        if (_injection != null) {
          _injection = _injection!.copyWith(
            data: [newRecord, ...history],
            total: _injection!.total + 1,
            from: 1,
            to: (_injection!.to ?? history.length) + 1,
            status: updatedStatus,
          );
        }

        doseController.text = newRecord.dose.toString();

        // Update dashboard using server data.
        if (Get.isRegistered<DashboardController>()) {
          Get.find<DashboardController>().updateInjection(
            dose: newRecord.dose,
            lastTakenAt: newRecord.takenAt ?? DateTime.now(),
          );
        }

        debugPrint('Injection dose saved successfully');
      } else {
        debugPrint('Error saving dose: $statusCode - ${response.body}');
      }
    } catch (e, stackTrace) {
      debugPrint('Error saving dose: $e');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      _isLoadingSave = false;
      update();
    }
  }

  Future<void> getInjectionSettings() async {
    if (_isLoadingSettings) return;

    _isLoadingSettings = true;
    update();

    try {
      final Response response = await injectionRepository
          .getInjectionsSettings();

      final int statusCode = response.statusCode ?? 0;

      if (statusCode >= 200 && statusCode < 300) {
        _injectionSettings = InjectionSettingsModel.fromJson(response.body);
      }
    } catch (e) {
      debugPrint('Error geting injection settings: $e');
    } finally {
      _isLoadingSettings = false;
      update();
    }
  }

  Future<void> updateInjectionSettings({
    required bool isEnabled,
    required String injectionName,
  }) async {
    if (_isUpdatingSettings) return;

    _isUpdatingSettings = true;
    update();

    try {
      final Response response = await injectionRepository
          .updateInjectionsSettings(isEnabled, injectionName);

      final int statusCode = response.statusCode ?? 0;

      if (statusCode >= 200 && statusCode < 300) {
        _injectionSettings = InjectionSettingsModel.fromJson(response.body);

        // Update dashboard
        if (Get.isRegistered<DashboardController>()) {
          Get.find<DashboardController>().updateUsesWeightLossInjections(
            isEnabled,
          );
        }

        showCustomSnackBar(
          isEnabled
              ? 'injection_enabled_successfully'.tr
              : 'injection_disabled_successfully'.tr,
          isError: false,
        );

        Get.close(1);
      }

      debugPrint('Error updating injection settings: $statusCode');
    } catch (e) {
      debugPrint('Error updating injection settings: $e');
    } finally {
      _isUpdatingSettings = false;
      update();
    }
  }

  Map<String, List<InjectionRecordModel>> get groupedHistory {
    final Map<String, List<InjectionRecordModel>> groups = {};

    for (final record in history) {
      final key = record.name.trim().isNotEmpty
          ? record.name.trim().toLowerCase()
          : 'unknown';

      groups.putIfAbsent(key, () => []);
      groups[key]!.add(record);
    }

    return groups;
  }

  String getInjectionGroupName(InjectionRecordModel record) {
    if (record.nameLabel.trim().isNotEmpty) {
      return record.nameLabel;
    }
    return 'نوع الحقن غير معروف';
  }

  @override
  void onClose() {
    doseController.dispose();
    super.onClose();
  }
}
