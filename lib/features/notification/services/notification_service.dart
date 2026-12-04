// ignore_for_file: deprecated_member_use

import 'dart:convert';
import 'dart:developer';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';

class NotificationService extends GetxService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'rafeek_notifications',
    'Rafeek Notifications',
    description: 'Rafeek app notifications',
    importance: Importance.high,
    playSound: true,
  );

  String? _fcmToken;

  bool _initialized = false;
  bool _isAuthenticated = false;
  bool _isSyncingToken = false;

  Future<void> Function(String token)? _registerDeviceCallback;

  String? get fcmToken => _fcmToken;

  Future<NotificationService> init() async {
    if (_initialized) return this;

    await _requestPermission();

    await _initializeLocalNotifications();

    await _createNotificationChannel();

    _configureForegroundPresentation();

    _listenToMessages();

    _listenToTokenRefresh();

    _initialized = true;

    log('NotificationService initialized');

    return this;
  }

  Future<void> _requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    log(
      'Notification permission: '
      '${settings.authorizationStatus}',
    );
  }

  Future<void> _configureForegroundPresentation() async {
    await _messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  Future<void> _initializeLocalNotifications() async {
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/launcher_icon',
    );

    const iosSettings = DarwinInitializationSettings();

    const initializationSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (response) {
        _handleLocalNotificationTap(response.payload);
      },
    );
  }

  Future<void> _createNotificationChannel() async {
    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);
  }

  Future<String?> getFcmToken() async {
    try {
      // On iOS, wait until APNs token is available.
      if (GetPlatform.isIOS) {
        final apnsToken = await _messaging.getAPNSToken();

        if (apnsToken == null) {
          log('APNs token is not available yet');
          return null;
        }
      }

      // Deprecated API, retained for compatibility
      // with the existing Laravel /devices endpoint.
      final token = await _messaging.getToken();

      if (token != null && token.isNotEmpty) {
        _fcmToken = token;
        log('FCM token received');
      }

      return token;
    } catch (e, stackTrace) {
      log('Unable to get FCM token', error: e, stackTrace: stackTrace);

      return null;
    }
  }

  void _listenToTokenRefresh() {
    _messaging.onTokenRefresh.listen(
      (newToken) async {
        log('FCM token refreshed');

        _fcmToken = newToken;

        if (_isAuthenticated) {
          await _syncTokenWithBackend();
        }
      },
      onError: (error) {
        log('FCM token refresh error: $error');
      },
    );
  }

  Future<void> registerDeviceAfterLogin({
    required Future<void> Function(String token) registerDevice,
  }) async {
    _isAuthenticated = true;

    _registerDeviceCallback = registerDevice;

    await _syncTokenWithBackend();
  }

  Future<void> _syncTokenWithBackend() async {
    if (!_isAuthenticated || _isSyncingToken) return;

    _isSyncingToken = true;

    try {
      final token = await getFcmToken();

      if (token == null || token.isEmpty) return;

      final callback = _registerDeviceCallback;

      if (callback == null) return;

      await callback(token);

      log('Device registered successfully');
    } catch (e, stackTrace) {
      log('Device registration failed', error: e, stackTrace: stackTrace);
    } finally {
      _isSyncingToken = false;
    }
  }

  void onLogout() {
    _isAuthenticated = false;
    _registerDeviceCallback = null;

    log('Notification authentication cleared');
  }

  void _listenToMessages() {
    // Foreground.
    FirebaseMessaging.onMessage.listen(_showForegroundNotification);

    // Background -> notification clicked.
    FirebaseMessaging.onMessageOpenedApp.listen(_handleRemoteNotificationTap);
  }

  Future<void> _showForegroundNotification(RemoteMessage message) async {
    final notification = message.notification;

    if (notification == null) return;

    // iOS displays foreground notification natively
    // through setForegroundNotificationPresentationOptions.
    // Avoid displaying it twice.
    if (GetPlatform.isIOS) return;

    await _localNotifications.show(
      id: message.hashCode,
      title: notification.title,
      body: notification.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channel.id,
          _channel.name,
          channelDescription: _channel.description,
          importance: Importance.high,
          priority: Priority.high,
          playSound: true,
          icon: '@mipmap/ic_launcher',
        ),
      ),
      payload: jsonEncode(message.data),
    );
  }

  Future<void> handleInitialMessage() async {
    final message = await _messaging.getInitialMessage();

    if (message != null) {
      _handleRemoteNotificationTap(message);
    }
  }

  void _handleRemoteNotificationTap(RemoteMessage message) {
    _navigateToNotification(message.data);
  }

  void _handleLocalNotificationTap(String? payload) {
    if (payload == null || payload.isEmpty) return;

    try {
      final data = jsonDecode(payload) as Map<String, dynamic>;

      _navigateToNotification(data);
    } catch (e) {
      log('Invalid notification payload: $e');
    }
  }

  void _navigateToNotification(Map<String, dynamic> data) {
    log('Notification data: $data');

    final type = data['type']?.toString();

    switch (type) {
      case 'notification':
        // Get.toNamed('/notifications');
        break;

      case 'meal':
        // Get.toNamed('/dashboard');
        break;

      default:
      // Get.toNamed('/notifications');
    }
  }
}
