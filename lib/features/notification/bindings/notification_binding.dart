import 'package:get/get.dart';
import 'package:rafeek_app/api/api_client.dart';
import 'package:rafeek_app/features/notification/controllers/notification_controller.dart';
import 'package:rafeek_app/features/notification/domain/repositories/notification_repository.dart';
import 'package:rafeek_app/features/notification/domain/repositories/notification_repository_interface.dart';

class NotificationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<NotificationRepositoryInterface>(
      () => NotificationRepository(apiClient: Get.find<ApiClient>()),
    );
    Get.lazyPut<NotificationController>(
      () => NotificationController(
        notificatonRepository: Get.find<NotificationRepositoryInterface>(),
      ),
    );
  }
}
