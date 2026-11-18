import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/util/dimensions.dart';

String? _lastMessage;
DateTime? _lastMessageTime;

void showCustomSnackBar(String? message, {bool isError = true}) {
  final currentMessage = message?.trim();

  if (currentMessage == null || currentMessage.isEmpty) return;

  final now = DateTime.now();

  final isDuplicate =
      _lastMessage == currentMessage &&
      _lastMessageTime != null &&
      now.difference(_lastMessageTime!).inMilliseconds < 3000;

  if (isDuplicate) {
    debugPrint('Duplicate Snackbar ignored: $currentMessage');
    return;
  }

  _lastMessage = currentMessage;
  _lastMessageTime = now;

  Get.showSnackbar(
    GetSnackBar(
      backgroundColor: isError ? Colors.red : Colors.green,
      message: currentMessage,
      duration: const Duration(seconds: 3),
      snackStyle: SnackStyle.FLOATING,
      margin: const EdgeInsets.all(Dimensions.paddingSizeSmall),
      borderRadius: Dimensions.radiusDefault,
      isDismissible: true,
      dismissDirection: DismissDirection.horizontal,
    ),
  );
}
