import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:rafeek_app/features/dashboard/controllers/dashboard_controller.dart';
import 'package:rafeek_app/features/notification/domain/models/notification_model.dart';
import 'package:rafeek_app/features/notification/domain/repositories/notification_repository_interface.dart';
import 'package:rafeek_app/features/notification/services/notification_service.dart';

class NotificationController extends GetxController {
  final NotificationRepositoryInterface notificatonRepository;

  NotificationController({required this.notificatonRepository});

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isLoadingMore = false;
  bool get isLoadingMore => _isLoadingMore;

  NotificationResponseModel? _notifications;
  NotificationResponseModel? get notifications => _notifications;

  List<NotificationModel> get notificationList => _notifications?.data ?? [];

  int get currentPage => _notifications?.currentPage ?? 0;

  int get lastPage => _notifications?.lastPage ?? 1;

  bool get hasMore =>
      _notifications != null &&
      currentPage < lastPage &&
      _notifications!.nextPageUrl != null;

  @override
  void onInit() {
    super.onInit();

    _clearSystemNotifications();

    getNotifications();
  }

  Future<void> _clearSystemNotifications() async {
    if (!Get.isRegistered<NotificationService>()) return;

    await Get.find<NotificationService>().clearAllNotifications();
  }

  /// Load the first page.
  Future<void> getNotifications() async {
    if (_isLoading || _isLoadingMore) return;

    _isLoading = true;
    update();

    try {
      final response = await notificatonRepository.getNotifications(page: 1);

      if (response.statusCode == 200 && response.body != null) {
        _notifications = NotificationResponseModel.fromJson(
          Map<String, dynamic>.from(response.body),
        );
      } else {
        debugPrint('Error getting notifications: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error getting notifications: $e');
    } finally {
      _isLoading = false;
      update();
    }
  }

  /// Load the next page and append notifications.
  Future<void> loadMoreNotifications() async {
    if (_isLoading || _isLoadingMore || !hasMore) return;

    _isLoadingMore = true;
    update();

    try {
      final response = await notificatonRepository.getNotifications(
        page: currentPage + 1,
      );

      if (response.statusCode == 200 && response.body != null) {
        final newPage = NotificationResponseModel.fromJson(
          Map<String, dynamic>.from(response.body),
        );

        final existingItems = notificationList;
        final existingIds = existingItems
            .map((notification) => notification.id)
            .toSet();

        final newItems = newPage.data
            .where((notification) => existingIds.add(notification.id))
            .toList();

        _notifications = newPage.copyWith(
          data: [...existingItems, ...newItems],
        );
      } else {
        debugPrint('Error loading more notifications: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error loading more notifications: $e');
    } finally {
      _isLoadingMore = false;
      update();
    }
  }

  /// Optimistically mark a notification as read.
  Future<void> markNotificationAsRead({required String notificationId}) async {
    final items = _notifications?.data;

    if (items == null) return;

    final index = items.indexWhere(
      (notification) => notification.id == notificationId,
    );

    if (index == -1 || items[index].isRead) return;

    final previousNotification = items[index];
    final dashboardController = Get.find<DashboardController>();

    final previousUnreadCount =
        dashboardController.summary?.user.unreadNotifications ?? 0;

    // Update the notification immediately.
    items[index] = previousNotification.copyWith(readAt: DateTime.now());

    // Update the dashboard unread count immediately.
    dashboardController.updateUnreadNotifications(
      previousUnreadCount > 0 ? previousUnreadCount - 1 : 0,
    );

    update();

    try {
      final response = await notificatonRepository.markNotificationAsRead(
        notificationId,
      );

      if (response.statusCode != 200 &&
          response.statusCode != 201 &&
          response.statusCode != 204) {
        throw Exception(
          'Failed to mark notification as read: '
          '${response.statusCode}',
        );
      }
    } catch (e) {
      // Roll back the notification if the API request fails.
      final currentItems = _notifications?.data;

      if (currentItems != null) {
        final currentIndex = currentItems.indexWhere(
          (notification) => notification.id == notificationId,
        );

        if (currentIndex != -1) {
          currentItems[currentIndex] = previousNotification;
        }
      }

      dashboardController.updateUnreadNotifications(previousUnreadCount);

      debugPrint('Error marking notification as read: $e');
    } finally {
      update();
    }
  }
}
