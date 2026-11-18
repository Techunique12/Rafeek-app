import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:rafeek_app/core/extension/date_time_extinsion.dart';

import 'package:rafeek_app/core/widgets/custom_text_field.dart';
import 'package:rafeek_app/core/widgets/premium_gate.dart';
import 'package:rafeek_app/features/subscription/screens/subscription_required_screen.dart';
import 'package:rafeek_app/util/dimensions.dart';
import 'package:rafeek_app/util/images.dart';

class CompanionScreen extends StatefulWidget {
  const CompanionScreen({super.key});

  @override
  State<CompanionScreen> createState() => _CompanionScreenState();
}

class _CompanionScreenState extends State<CompanionScreen> {
  final TextEditingController messageController = TextEditingController();

  final ScrollController scrollController = ScrollController();

  final FocusNode messageFocusNode = FocusNode();

  late final List<Map<String, dynamic>> messages;

  @override
  void initState() {
    super.initState();

    messages = [
      {
        'textKey': 'welcome_companion_message',
        'isUser': false,
        'time': '9:41 AM',
        'date': DateTime(2026, 10, 16),
      },
      {
        'textKey': 'quick_meal_request',
        'isUser': true,
        'time': '9:42 AM',
        'date': DateTime(2026, 10, 17),
      },
      {
        'textKey': 'grilled_chicken_suggestion',
        'isUser': false,
        'time': '9:42 AM',
        'date': DateTime(2026, 10, 17),
      },
      {
        'textKey': 'another_option_request',
        'isUser': true,
        'time': '9:43 AM',
        'date': DateTime(2026, 10, 17),
      },
    ];
  }

  @override
  void dispose() {
    messageController.dispose();
    scrollController.dispose();
    messageFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: PremiumGate(
          fallback: SubscriptionRequiredScreen(),
          child: Column(
            children: [
              _buildHeader(colors),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 20.h,
                  ),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    final messageDate = message['date'] as DateTime;

                    final bool showDate =
                        index == 0 ||
                        !messageDate.isSameDate(
                          messages[index - 1]['date'] as DateTime,
                        );

                    return Column(
                      children: [
                        if (showDate) _buildDateLabel(messageDate, colors),
                        _buildMessage(
                          text: message.containsKey('textKey')
                              ? (message['textKey'] as String).tr
                              : message['text'] as String,
                          isUser: message['isUser'] as bool,
                          time: message['time'] as String,
                          colors: colors,
                        ),
                      ],
                    );
                  },
                ),
              ),
              _buildMessageInput(colors),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ColorScheme colors) {
    return Container(
      height: 68.h,
      width: double.infinity,
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(32.r),
        boxShadow: [
          BoxShadow(
            color: colors.onSurface.withValues(alpha: 0.12),
            blurRadius: 12.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      alignment: Alignment.center,

      margin: EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSizeExtraLarge.w,
      ),
      child: ListTile(
        leading: Container(
          width: 48.w,
          height: 48.w,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text('🤖', style: TextStyle(fontSize: 27.sp)),
        ),
        title: Text(
          'smart_companion'.tr,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: Colors.white,
            fontSize: Dimensions.fontSizeDefault.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildMessage({
    required String text,
    required bool isUser,
    required String time,
    required ColorScheme colors,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Row(
        mainAxisAlignment: isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            Container(
              margin: EdgeInsetsDirectional.only(end: 8.w, top: 4.h),
              decoration: BoxDecoration(
                color: colors.onSurface.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              padding: EdgeInsets.all(Dimensions.paddingSizeSmall),
              alignment: Alignment.center,
              child: Image.asset(Images.smartCompanion, width: 20.w),
            ),
          ],
          Flexible(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 13.h),
              decoration: BoxDecoration(
                color: isUser ? colors.onSurface : colors.surface,
                borderRadius: BorderRadiusDirectional.only(
                  topEnd: Radius.circular(24.r),
                  topStart: Radius.circular(24.r),
                  bottomEnd: Radius.circular(isUser ? 24.r : 6.r),
                  bottomStart: Radius.circular(isUser ? 6.r : 24.r),
                ),
                boxShadow: [
                  BoxShadow(
                    color: colors.onSurface.withValues(alpha: 0.12),
                    blurRadius: 12.r,
                    offset: Offset(0, 4.h),
                  ),
                ],
              ),
              child: Text(
                text,
                style: TextStyle(
                  color: isUser ? colors.onPrimary : colors.onSurface,
                  fontSize: Dimensions.fontSizeSmall.sp,
                  height: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageInput(ColorScheme colors) {
    return Container(
      padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 12.h),
      decoration: BoxDecoration(
        color: colors.surface,
        boxShadow: [
          BoxShadow(
            color: colors.shadow.withValues(alpha: 0.05),
            blurRadius: 12.r,
            offset: Offset(0, -3.h),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: CustomTextField(
              controller: messageController,
              focusNode: messageFocusNode,
              hint: 'type_message'.tr,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.send,
              maxLines: 4,
              onSubmitted: (_) => sendMessage(),
              fillColor: colors.surfaceContainerHighest,
              borderRadius: 30.r,
              suffixWidget: IconButton(
                onPressed: () {},
                icon: Icon(
                  Icons.mic_none_rounded,
                  size: Dimensions.iconSizeDefault.sp,
                ),
              ),
            ),
          ),
          SizedBox(width: 8.w),
          IconButton(
            onPressed: sendMessage,
            style: IconButton.styleFrom(
              backgroundColor: colors.onSurface,
              foregroundColor: colors.onPrimary,
              padding: EdgeInsets.all(12.sp),
            ),
            icon: Icon(Icons.send_rounded, size: Dimensions.iconSizeDefault.sp),
          ),
        ],
      ),
    );
  }

  Widget _buildDateLabel(DateTime date, ColorScheme colors) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    final messageDate = DateTime(date.year, date.month, date.day);

    final String label;

    if (messageDate.isSameDate(today)) {
      label = 'today'.tr;
    } else if (messageDate.isSameDate(yesterday)) {
      label = 'yesterday'.tr;
    } else {
      label = date.formatDay;
    }

    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: Text(
        label,
        style: TextStyle(
          color: colors.onSurfaceVariant,
          fontSize: Dimensions.fontSizeExtraSmall.sp,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  void sendMessage() {
    final text = messageController.text.trim();

    if (text.isEmpty) return;

    final now = DateTime.now();

    setState(() {
      messages.add({
        'text': text,
        'isUser': true,
        'time': TimeOfDay.fromDateTime(now).format(context),
        'date': DateTime(now.year, now.month, now.day),
      });
    });

    messageController.clear();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }
}
