import 'package:get/get_connect/http/src/response/response.dart';

abstract class NotificationRepositoryInterface {
  Future<Response> getNotifications({int page = 1});

  Future<Response> markNotificationAsRead(String notificationId);
}
