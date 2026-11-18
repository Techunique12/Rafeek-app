import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/core/widgets/custom_snackbar_widget.dart';

import '../domain/models/sos_feelings_response_model.dart';
import '../domain/models/sos_response_model.dart';
import '../domain/repositories/sos_repository_interface.dart';

class SosController extends GetxController {
  final SosRepositoryInterface sosRepository;

  SosController({required this.sosRepository});

  bool _isLoadingFeelings = false;
  bool get isLoadingFeelings => _isLoadingFeelings;

  bool _isLoadingSuggestions = false;
  bool get isLoadingSuggestions => _isLoadingSuggestions;

  bool _isSavingFeelingBetter = false;
  bool get isSavingFeelingBetter => _isSavingFeelingBetter;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  List<SosFeelingModel> _feelings = [];
  List<SosFeelingModel> get feelings => _feelings;

  SosResponseModel? _sosResponse;
  SosResponseModel? get sosResponse => _sosResponse;

  bool get showSuggestions => _sosResponse != null;

  Future<void> open() async {
    _sosResponse = null;
    _errorMessage = null;
    update();

    await getFeelings();
  }

  Future<void> getFeelings() async {
    if (_isLoadingFeelings) return;

    _isLoadingFeelings = true;
    _errorMessage = null;
    update();

    try {
      final response = await sosRepository.getFeelings();

      if (response.statusCode == 200 && response.body != null) {
        final body = response.body;
        final dynamic data = body is Map && body.containsKey('data')
            ? body['data']
            : body;

        if (data is Map<String, dynamic>) {
          final model = SosFeelingsResponseModel.fromJson(data);
          _feelings = model.feelings;
        } else {
          _errorMessage = 'invalid_response';
        }
      } else {
        _errorMessage = 'something_went_wrong';
      }
    } catch (e, stackTrace) {
      debugPrint('SOS feelings error: $e');
      debugPrintStack(stackTrace: stackTrace);
      _errorMessage = 'something_went_wrong';
    } finally {
      _isLoadingFeelings = false;
      update();
    }
  }

  Future<void> selectFeeling(String feelingKey) async {
    if (_isLoadingSuggestions) return;

    _isLoadingSuggestions = true;
    _errorMessage = null;
    update();

    try {
      final response = await sosRepository.getFeelingSuggestions(feelingKey);

      if (response.statusCode == 200 && response.body != null) {
        final body = response.body;
        final dynamic data = body is Map && body.containsKey('data')
            ? body['data']
            : body;

        if (data is Map<String, dynamic>) {
          _sosResponse = SosResponseModel.fromJson(data);
        } else {
          _errorMessage = 'invalid_response';
        }
      } else {
        _errorMessage = 'something_went_wrong';
      }
    } catch (e, stackTrace) {
      debugPrint('SOS suggestions error: $e');
      debugPrintStack(stackTrace: stackTrace);
      _errorMessage = 'something_went_wrong';
    } finally {
      _isLoadingSuggestions = false;
      update();
    }
  }

  void backToFeelings() {
    _sosResponse = null;
    _errorMessage = null;
    update();
  }

  Future<void> feelBetter() async {
    final responseModel = _sosResponse;
    if (responseModel == null || _isSavingFeelingBetter) {
      return;
    }

    _isSavingFeelingBetter = true;
    update();

    try {
      final response = await sosRepository.feelBetter(responseModel.id);

      final int statusCode = response.statusCode ?? 0;

      if (statusCode >= 200 && statusCode < 300) {
        Get.back();

        showCustomSnackBar('feeling_better_success'.tr, isError: false);
      } else {
        showCustomSnackBar('sos_error_message'.tr);
      }
    } catch (e) {
      debugPrint('SOS feel better error: $e');
      return;
    } finally {
      _isSavingFeelingBetter = false;
      update();
    }
  }
}
