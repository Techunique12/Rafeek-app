import 'package:get/get_connect/http/src/response/response.dart';
import 'package:rafeek_app/api/api_client.dart';
import 'package:rafeek_app/features/notification/domain/repositories/notification_repository_interface.dart';
import 'package:rafeek_app/util/app_constants.dart';

class NotificationRepository implements NotificationRepositoryInterface {
  final ApiClient apiClient;

  NotificationRepository({required this.apiClient});

  @override
  Future<Response> getNotifications({int page = 1}) {
    return apiClient.getData('${AppConstants.notifications}?page=$page');
  }

  @override
  Future<Response> markNotificationAsRead(String notificationId) {
    return apiClient.postData(
      AppConstants.notificationRead(notificationId),
      {},
    );
  }
}
