import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:rafeek_app/core/food/domain/models/food_model.dart';
import 'package:rafeek_app/core/food/domain/repositories/food_repository_interface.dart';
import 'package:rafeek_app/core/widgets/custom_snackbar_widget.dart';

import 'package:rafeek_app/features/dashboard/controllers/dashboard_controller.dart';
import 'package:rafeek_app/features/log/domain/models/custom_meal_request_model.dart';
import 'package:rafeek_app/features/log/domain/models/meal_log_model.dart';
import 'package:rafeek_app/features/log/domain/repositories/log_repository_interface.dart';
import 'package:rafeek_app/features/navigation/controllers/navigation_controller.dart';
import 'package:rafeek_app/helper/route_helper.dart';

class LogController extends GetxController {
  final LogRepositoryInterface logRepository;
  final FoodRepositoryInterface foodRepository;

  LogController({required this.logRepository, required this.foodRepository});

  // Today log
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  MealLogModel? _log;
  MealLogModel? get log => _log;

  // Add foods
  bool _isAddingFoods = false;
  bool get isAddingFoods => _isAddingFoods;

  // Search foods
  bool _isFoodsLoading = false;
  bool get isFoodsLoading => _isFoodsLoading;

  bool _isLoadingMore = false;
  bool get isLoadingMore => _isLoadingMore;

  bool _isAddingMeal = false;
  bool get isAddingMeal => _isAddingMeal;

  bool _isScanMeal = false;
  bool get isScanMeal => _isScanMeal;

  String? _foodsError;
  String? get foodsError => _foodsError;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  List<FoodModel> _foods = [];
  List<FoodModel> get foods => _foods;

  int _currentPage = 1;
  int _lastPage = 1;
  int _totalFoods = 0;

  int get currentPage => _currentPage;
  int get totalFoods => _totalFoods;

  bool get hasMorePages => _currentPage < _lastPage;

  // Prevent stale search requests from overwriting newer results.
  int _searchRequestId = 0;

  // Selected foods remain selected when the search results change.
  final Map<int, FoodModel> _selectedFoods = {};
  Map<int, FoodModel> get selectedFoods => _selectedFoods;

  Timer? _debounce;

  @override
  void onInit() {
    super.onInit();
    getTodayLog();
  }

  Future<void> getTodayLog() async {
    if (_isLoading) return;

    _isLoading = true;
    update();

    try {
      final Response response = await logRepository.getTodayLog();

      if (response.statusCode == 200 && response.body != null) {
        _log = MealLogModel.fromJson(Map<String, dynamic>.from(response.body));
      } else {
        debugPrint('Failed to get today meal log: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error getting today meal log: $e');
    } finally {
      _isLoading = false;
      update();
    }
  }

  Future<bool> addFoods({
    required List<AddMealItemModel> items,
    required String mealType,
  }) async {
    if (items.isEmpty || _isAddingFoods) {
      return false;
    }

    _isAddingFoods = true;
    update();

    try {
      final response = await logRepository.addFoodsInGrams(items, mealType);

      final int statusCode = response.statusCode ?? 0;

      if (statusCode < 200 || statusCode >= 300) {
        debugPrint('Failed to add foods: $statusCode');
        return false;
      }

      // Refresh the meal log after successful addition.
      _scheduleRelatedTabsRefresh();

      return true;
    } catch (e, stackTrace) {
      debugPrint('Error adding foods: $e');
      debugPrintStack(stackTrace: stackTrace);
      return false;
    } finally {
      _isAddingFoods = false;
      update();
    }
  }

  Future<void> addSelectedFoods({required String mealType}) async {
    if (_selectedFoods.isEmpty || _isAddingFoods) {
      return;
    }

    try {
      // Validate selected calories against the dashboard's remaining calories.
      if (!Get.isRegistered<DashboardController>()) {
        debugPrint('DashboardController is not registered.');
        showCustomSnackBar('failed_to_add_foods'.tr);
        return;
      }

      final dashboardController = Get.find<DashboardController>();

      final double selectedCalories = _selectedFoods.values.fold<double>(
        0,
        (total, food) => total + food.calories,
      );

      if (selectedCalories > dashboardController.remainingCalories) {
        showCustomSnackBar('selected_calories_below_required'.tr);
        return;
      }

      final List<AddMealItemModel> items = _selectedFoods.values.map((food) {
        // If servingGrams is null, the food was added by the user (custom food),
        // so use quantity = 1 instead of grams.
        final servingGrams = food.servingGrams;

        return AddMealItemModel(
          foodId: food.id,
          quantity: servingGrams?.toDouble() ?? 1,
          quantityType: servingGrams == null ? 'quantity' : 'grams',
        );
      }).toList();

      final bool success = await addFoods(items: items, mealType: mealType);

      if (success) {
        dashboardController.addConsumedCalories(selectedCalories.toInt());
        Get.back();
      }
    } catch (e) {
      debugPrint('Error adding selected foods: $e');
    }
  }

  Future<void> searchFoods(String query) async {
    final String normalizedQuery = query.trim();

    // Skip duplicate searches only when there are valid results
    // and no current request is loading.
    if (normalizedQuery == _searchQuery &&
        _foods.isNotEmpty &&
        !_isFoodsLoading) {
      return;
    }

    _searchQuery = normalizedQuery;
    _searchRequestId++;

    _currentPage = 1;
    _lastPage = 1;
    _totalFoods = 0;
    _foods = [];
    _foodsError = null;
    _isLoadingMore = false;

    update();

    await loadFoods();
  }

  Future<void> loadFoods({bool loadMore = false}) async {
    if (loadMore) {
      if (_isFoodsLoading || _isLoadingMore || !hasMorePages) {
        return;
      }

      _isLoadingMore = true;
    } else {
      _isFoodsLoading = true;
      _foodsError = null;
    }

    final int requestId = _searchRequestId;
    final int requestedPage = loadMore ? _currentPage + 1 : 1;
    final String requestedQuery = _searchQuery;

    update();

    try {
      final Response response = await foodRepository.searchFoods(
        search: requestedQuery,
        page: requestedPage,
      );

      // Ignore responses belonging to older search requests.
      if (requestId != _searchRequestId) return;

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
        _foodsError = null;
      } else {
        _foodsError = response.statusText ?? 'Failed to load foods';
      }
    } catch (e, stackTrace) {
      if (requestId == _searchRequestId) {
        _foodsError = e.toString();

        debugPrint('Error loading foods: $e');
        debugPrintStack(stackTrace: stackTrace);
      }
    } finally {
      // Only the latest request may update the current loading state.
      if (requestId == _searchRequestId) {
        _isFoodsLoading = false;
        _isLoadingMore = false;
        update();
      }
    }
  }

  void onSearchChanged(String value) {
    _debounce?.cancel();

    _debounce = Timer(
      const Duration(milliseconds: 400),
      () => searchFoods(value),
    );
  }

  Future<void> loadMoreFoods() async {
    await loadFoods(loadMore: true);
  }

  void toggleFood(FoodModel food, bool? value) {
    if (value == true) {
      _selectedFoods[food.id] = food;
    } else {
      _selectedFoods.remove(food.id);
    }

    update();
  }

  void clearSelectedFoods() {
    _selectedFoods.clear();
  }

  Future<void> addCustomMeal(CustomMealRequestModel meal) async {
    if (_isAddingMeal) return;

    _isAddingMeal = true;
    update();

    try {
      if (!Get.isRegistered<DashboardController>()) {
        debugPrint('DashboardController is not registered.');
        showCustomSnackBar('failed_to_add_foods'.tr);
        return;
      }

      final dashboardController = Get.find<DashboardController>();

      final int calories =
          ((meal.carbs ?? 0) * 4) +
          ((meal.protein ?? 0) * 4) +
          ((meal.fat ?? 0) * 9);

      if (calories > dashboardController.remainingCalories) {
        showCustomSnackBar('selected_calories_below_required'.tr);
        return;
      }

      final Response response = await logRepository.addCustomMeal(meal);
      final int statusCode = response.statusCode ?? 0;

      if (statusCode < 200 || statusCode >= 300) {
        debugPrint('Failed to add custom meal: $statusCode');
        showCustomSnackBar('failed_to_add_foods'.tr);
        return;
      }

      _scheduleRelatedTabsRefresh();

      dashboardController.addConsumedCalories(calories);

      Get.back();

      final data = response.body['data'];
      final mealType = data['meal_type'] ?? '';

      showCustomSnackBar(
        'add_meal_success'.trParams({'type': mealType.toString().tr}),
        isError: false,
      );
    } catch (e) {
      debugPrint('Error adding custom meal: $e');
    } finally {
      _isAddingMeal = false;
      update();
    }
  }

  Future<void> scanMeal({required File mealImage}) async {
    if (_isScanMeal) return;

    if (!await mealImage.exists()) {
      debugPrint('Meal image does not exist: ${mealImage.path}');
      return;
    }

    final int imageSize = await mealImage.length();

    if (imageSize == 0) {
      debugPrint('Meal image is empty');
      return;
    }

    _isScanMeal = true;
    update();

    try {
      final Response response = await logRepository.scanMeal(mealImage);

      final int statusCode = response.statusCode ?? 0;

      if (statusCode < 200 || statusCode >= 300) {
        debugPrint('Failed to scan meal: $statusCode');

        return;
      }
    } catch (e) {
      debugPrint('Error scanning meal image: $e');
    } finally {
      _isScanMeal = false;
      update();
    }
  }

  Future<void> openMealCamera() async {
    if (_isScanMeal) return;

    try {
      final result = await Get.toNamed(RouteHelper.customCamera);

      if (result == null) {
        debugPrint('No image returned from camera');
        return;
      }

      if (result is! File) {
        debugPrint('Invalid camera result type: ${result.runtimeType}');
        return;
      }

      final File mealImage = result;

      if (!await mealImage.exists()) {
        debugPrint('Image file does not exist: ${mealImage.path}');
        return;
      }

      await scanMeal(mealImage: mealImage);
    } catch (e) {
      debugPrint('Error opening meal camera: $e');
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

  @override
  void onClose() {
    _debounce?.cancel();
    super.onClose();
  }
}
