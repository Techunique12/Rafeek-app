import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/core/extension/date_time_extinsion.dart';

import 'package:rafeek_app/features/notification/controllers/notification_controller.dart';
import 'package:rafeek_app/util/dimensions.dart';
import 'package:rafeek_app/util/images.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late final ScrollController _scrollController;

  NotificationController? _notificationController;

  @override
  void initState() {
    super.initState();

    _scrollController = ScrollController()..addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;

    final position = _scrollController.position;

    if (position.pixels >= position.maxScrollExtent - 200) {
      final controller = _notificationController;

      if (controller != null &&
          !controller.isLoading &&
          !controller.isLoadingMore &&
          controller.hasMore) {
        controller.loadMoreNotifications();
      }
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'notifications'.tr,
          style: TextStyle(
            fontSize: Dimensions.fontSizeLarge.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: GetBuilder<NotificationController>(
        builder: (controller) {
          _notificationController = controller;

          if (controller.isLoading && controller.notifications == null) {
            return const Center(child: CircularProgressIndicator.adaptive());
          }

          final items = controller.notificationList;

          return RefreshIndicator.adaptive(
            onRefresh: controller.getNotifications,
            child: items.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.65,
                        child: _buildEmptyNotification(colors),
                      ),
                    ],
                  )
                : ListView.separated(
                    controller: _scrollController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
                    itemCount:
                        items.length + (controller.isLoadingMore ? 1 : 0),
                    separatorBuilder: (_, _) => SizedBox(height: 12.h),
                    itemBuilder: (context, index) {
                      if (index >= items.length) {
                        return Padding(
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                          child: const Center(
                            child: CircularProgressIndicator.adaptive(),
                          ),
                        );
                      }

                      final notification = items[index];
                      final isUnread = !notification.isRead;
                      final type = notification.data.type.toLowerCase();

                      final Color iconColor;
                      final IconData iconData;

                      switch (type) {
                        case 'water':
                          iconColor = const Color(0xFF2589D8);
                          iconData = Icons.water_drop_rounded;
                          break;

                        case 'calories':
                          iconColor = const Color(0xFFEA8841);
                          iconData = Icons.local_fire_department_rounded;
                          break;

                        case 'injection':
                          iconColor = const Color(0xFF8E6BC8);
                          iconData = Icons.vaccines_rounded;
                          break;

                        default:
                          iconColor = colors.primary;
                          iconData = Icons.notifications_active_rounded;
                      }

                      return InkWell(
                        onTap: () {
                          if (isUnread) {
                            controller.markNotificationAsRead(
                              notificationId: notification.id,
                            );
                          }
                        },
                        borderRadius: BorderRadius.circular(20.r),
                        child: Container(
                          padding: EdgeInsets.all(16.w),
                          decoration: BoxDecoration(
                            color: isUnread
                                ? colors.surface
                                : colors.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(20.r),
                            border: Border.all(
                              color: isUnread
                                  ? colors.primary.withValues(alpha: 0.18)
                                  : colors.outlineVariant.withValues(
                                      alpha: 0.35,
                                    ),
                            ),
                            boxShadow: [
                              if (isUnread)
                                BoxShadow(
                                  color: colors.onSurface.withValues(
                                    alpha: 0.12,
                                  ),
                                  blurRadius: 12.r,
                                  offset: Offset(0, 4.h),
                                ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(iconData, color: iconColor, size: 24.sp),
                                  SizedBox(width: 8.w),
                                  Expanded(
                                    child: Text(
                                      notification.data.title,
                                      style: TextStyle(
                                        fontSize: Dimensions.fontSizeDefault.sp,
                                        fontWeight: isUnread
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: colors.onSurface,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 8.w),
                                  Text(
                                    notification
                                            .createdAt
                                            ?.formatNotificationDate ??
                                        '',
                                    style: TextStyle(
                                      fontSize:
                                          Dimensions.fontSizeExtraSmall.sp,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 10.h),
                              Text(
                                notification.data.body,
                                style: TextStyle(
                                  fontSize: Dimensions.fontSizeSmall.sp,
                                  color: colors.onSurfaceVariant,
                                  height: 1.6,
                                ),
                              ),
                              SizedBox(height: 10.h),
                              Row(
                                children: [
                                  Icon(
                                    Icons.circle,
                                    color: isUnread
                                        ? const Color(0xffEFC144)
                                        : const Color(0xff44EF69),
                                    size: Dimensions.iconSizeExtraSmall.sp,
                                  ),
                                  SizedBox(width: 8.w),
                                  Text(
                                    isUnread ? 'unread'.tr : 'read'.tr,
                                    style: TextStyle(
                                      fontSize:
                                          Dimensions.fontSizeExtraSmall.sp,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyNotification(ColorScheme colors) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(Images.noNotification, width: 120.w),
          SizedBox(height: 30.h),
          Text(
            'no_notifications'.tr,
            style: TextStyle(
              fontSize: Dimensions.fontSizeLarge.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 15.h),
          Text(
            'notifications_will_appear_here'.tr,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.outlineVariant,
              fontSize: Dimensions.fontSizeDefault.sp,
            ),
          ),
        ],
      ),
    );
  }
}
