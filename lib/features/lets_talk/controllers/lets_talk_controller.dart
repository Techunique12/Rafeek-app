import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:rafeek_app/core/widgets/custom_snackbar_widget.dart';
import 'package:rafeek_app/core/food/domain/models/food_model.dart';
import 'package:rafeek_app/core/food/domain/repositories/food_repository_interface.dart';
import 'package:rafeek_app/features/dashboard/controllers/dashboard_controller.dart';
import 'package:rafeek_app/features/lets_talk/domain/repositories/lets_talk_repository_interface.dart';
import 'package:rafeek_app/features/navigation/controllers/navigation_controller.dart';

class LetsTalkController extends GetxController {
  final LetsTalkRepositoryInterface repository;
  final FoodRepositoryInterface foodRepository;

  LetsTalkController({required this.repository, required this.foodRepository});

  // Search and pagination
  final TextEditingController searchController = TextEditingController();
  Timer? _debounce;

  List<FoodModel> _foods = [];
  List<FoodModel> get foods => _foods;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isLoadingMore = false;
  bool get isLoadingMore => _isLoadingMore;

  String? _foodsError;
  String? get foodsError => _foodsError;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  int _currentPage = 1;
  int get currentPage => _currentPage;

  int _lastPage = 1;
  int get lastPage => _lastPage;

  int _totalFoods = 0;
  int get totalFoods => _totalFoods;

  bool get hasMorePages => _currentPage < _lastPage;

  // Request tracking
  int _requestId = 0;

  // Selected food and quantity
  FoodModel? _selectedFood;
  FoodModel? get selectedFood => _selectedFood;

  int _quantity = 1;
  int get quantity => _quantity;

  String get unit => _selectedFood?.unit ?? '';

  // Screen state
  bool _showDecision = false;
  bool get showDecision => _showDecision;

  int _decisionNumber = 1;
  int get decisionNumber => _decisionNumber;

  // Daily calories
  int _remainingCalories = 0;
  int get remainingCalories => _remainingCalories;

  int _consumedCalories = 0;
  int get consumedCalories => _consumedCalories;

  // Analyze decision
  Map<String, dynamic>? _decisionResult;
  Map<String, dynamic>? get decisionResult => _decisionResult;

  bool _isAnalyzing = false;
  bool get isAnalyzing => _isAnalyzing;

  String? _decisionError;
  String? get decisionError => _decisionError;

  // Save meal
  bool _isSavingMeal = false;
  bool get isSavingMeal => _isSavingMeal;

  String? _saveMealError;
  String? get saveMealError => _saveMealError;

  // Calculated values
  int get totalCalories =>
      _selectedFood == null ? 0 : (_selectedFood!.calories * _quantity).round();

  double get mediumQuantity => _quantity / 2.0;

  int get fullCalories => totalCalories;

  int get mediumCalories => _selectedFood == null
      ? 0
      : (_selectedFood!.calories * mediumQuantity).round();

  int get savedCalories => fullCalories - mediumCalories;

  int get chosenCalories =>
      _decisionNumber == 1 ? fullCalories : mediumCalories;

  int get remainingAfterFull => _remainingCalories - fullCalories;

  int get remainingAfterMedium => _remainingCalories - mediumCalories;

  int percentageOfRemaining(int calories) {
    if (_remainingCalories <= 0) return 0;
    return ((calories / _remainingCalories) * 100).round();
  }

  bool isHighRemaining(int calories) => percentageOfRemaining(calories) >= 30;

  @override
  void onInit() {
    super.onInit();
    loadDailyCalories();
    loadFoods();
  }

  // Load calories from DashboardController.
  void loadDailyCalories() {
    if (!Get.isRegistered<DashboardController>()) return;

    final dashboard = Get.find<DashboardController>();

    _consumedCalories = dashboard.consumedCalories;
    _remainingCalories = dashboard.remainingCalories;

    update();
  }

  // Search
  void onSearchChanged(String value) {
    _searchQuery = value.trim();

    _debounce?.cancel();

    _debounce = Timer(const Duration(milliseconds: 400), () => loadFoods());
  }

  // Load foods with pagination and outdated-request protection.
  Future<void> loadFoods({bool loadMore = false}) async {
    if (loadMore) {
      if (_isLoading || _isLoadingMore || !hasMorePages) return;
      _isLoadingMore = true;
    } else {
      _isLoading = true;
      _currentPage = 1;
      _foodsError = null;
    }

    final requestId = ++_requestId;

    update();

    try {
      final response = await foodRepository.searchFoods(
        search: _searchQuery,
        page: loadMore ? _currentPage + 1 : 1,
      );

      // Ignore responses belonging to outdated requests.
      if (requestId != _requestId) return;

      if (response.statusCode == 200 && response.body != null) {
        final result = FoodsResponseModel.fromJson(
          Map<String, dynamic>.from(response.body),
        );

        if (loadMore) {
          _foods.addAll(result.data);
        } else {
          _foods = result.data;
        }

        _currentPage = result.currentPage;
        _lastPage = result.lastPage;
        _totalFoods = result.total;
      } else {
        _foodsError = response.statusText ?? 'Failed to load foods';
      }
    } catch (e, stackTrace) {
      if (requestId != _requestId) return;

      _foodsError = e.toString();

      debugPrint('Error loading foods: $e');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      if (requestId == _requestId) {
        _isLoading = false;
        _isLoadingMore = false;
        update();
      }
    }
  }

  Future<void> loadMoreFoods() => loadFoods(loadMore: true);

  // Select a food.
  void selectFood(FoodModel food) {
    if (_remainingCalories < food.calories) {
      showCustomSnackBar('selected_calories_below_required'.tr);
      return;
    }
    _selectedFood = food;
    _quantity = 1;
    _decisionNumber = 1;
    _showDecision = false;
    _decisionResult = null;
    _decisionError = null;
    _saveMealError = null;

    update();
  }

  // Increase quantity without exceeding remaining calories.
  void increaseQuantity() {
    if (_quantity >= 99 || _selectedFood == null) return;

    final nextQuantity = _quantity + 1;
    final nextCalories = (_selectedFood!.calories * nextQuantity).round();

    if (nextCalories > _remainingCalories) return;

    _quantity = nextQuantity;
    _decisionResult = null;
    _decisionError = null;

    update();
  }

  void decreaseQuantity() {
    if (_quantity <= 1) return;

    _quantity--;
    _decisionResult = null;
    _decisionError = null;

    update();
  }

  void setQuantity(int value) {
    if (value < 1 || value > 99) return;

    _quantity = value;
    _decisionResult = null;
    _decisionError = null;

    update();
  }

  void selectDecision(int number) {
    if (number != 1 && number != 2) return;

    _decisionNumber = number;
    update();
  }

  void showDecisionScreen() {
    _showDecision = true;
    update();
  }

  void backToQuantity() {
    _showDecision = false;
    update();
  }

  void clearSelection() {
    _selectedFood = null;
    _quantity = 1;
    _decisionNumber = 1;
    _showDecision = false;
    _decisionResult = null;
    _decisionError = null;
    _saveMealError = null;

    update();
  }

  // Analyze the selected meal decision.
  Future<bool> analyzeDecision() async {
    if (_selectedFood == null || _isAnalyzing) return false;

    _isAnalyzing = true;
    _decisionError = null;
    _decisionResult = null;

    update();

    try {
      final response = await repository.analyzeDecision(
        body: {'food_id': _selectedFood!.id, 'quantity': _quantity},
      );

      if (response.statusCode == 200 && response.body != null) {
        _decisionResult = Map<String, dynamic>.from(response.body);
        return true;
      }

      _decisionError = response.statusText ?? 'Failed to analyze decision';

      return false;
    } catch (e, stackTrace) {
      _decisionError = e.toString();

      debugPrint('Error analyzing decision: $e');
      debugPrintStack(stackTrace: stackTrace);

      return false;
    } finally {
      _isAnalyzing = false;
      update();
    }
  }

  // Save the selected meal.
  Future<String> saveChosenMeal() async {
    if (_selectedFood == null || _isSavingMeal) return '';

    _isSavingMeal = true;
    _saveMealError = null;

    update();

    try {
      final selectedQuantity = _decisionNumber == 1
          ? _quantity.toDouble()
          : mediumQuantity;

      final response = await repository.saveMeal(
        body: {
          'items': [
            {'food_id': _selectedFood!.id, 'quantity': selectedQuantity},
          ],
        },
      );

      final int statusCode = response.statusCode ?? 0;

      if (statusCode >= 200 && statusCode < 300) {
        final data = response.body['data'] as List;
        final mealType = data.first['meal_type'] ?? '';

        backToSearch();
        return mealType;
      }

      _saveMealError = response.statusText ?? 'Failed to save meal';

      return '';
    } catch (e, stackTrace) {
      _saveMealError = e.toString();

      debugPrint('Error saving meal: $e');
      debugPrintStack(stackTrace: stackTrace);

      return '';
    } finally {
      _isSavingMeal = false;
      update();
    }
  }

  // Schedule refreshes for related tabs.
  void _scheduleRelatedTabsRefresh() {
    if (!Get.isRegistered<NavigationController>()) return;

    Get.find<NavigationController>().scheduleRelatedPagesRefresh(
      dashboard: true,
      log: true,
    );
  }

  // Save meal and schedule updates for Dashboard and Log.
  Future<void> saveMeal() async {
    final mealType = await saveChosenMeal();

    if (mealType == '') {
      // if (_saveMealError != null) {
      //   showCustomSnackBar(_saveMealError!);
      // }
      return;
    }

    _scheduleRelatedTabsRefresh();

    showCustomSnackBar(
      'add_meal_success'.trParams({'type': mealType.toString().tr}),
      isError: false,
    );
  }

  Future<void> goToDecision() async {
    final success = await analyzeDecision();

    if (success) {
      showDecisionScreen();
    }
  }

  void backToSearch() {
    clearSelection();
    searchController.clear();
    onSearchChanged('');
  }

  @override
  void onClose() {
    _debounce?.cancel();
    searchController.dispose();
    super.onClose();
  }
}
