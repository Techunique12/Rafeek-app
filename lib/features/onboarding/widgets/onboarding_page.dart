import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'package:rafeek_app/features/onboarding/widgets/onboarding_progress_widget.dart';
import 'package:rafeek_app/util/dimensions.dart';
import 'package:rafeek_app/util/images.dart';

class OnboardingPage extends StatefulWidget {
  final String coverImage;
  final String title;
  final bool lastPage;

  final bool animateLogo;
  final VoidCallback? onAnimationFinished;

  const OnboardingPage({
    super.key,
    required this.coverImage,
    required this.title,
    this.lastPage = false,
    this.animateLogo = false,
    this.onAnimationFinished,
  });

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  bool _startAnimation = false;

  @override
  void initState() {
    super.initState();

    if (widget.animateLogo) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        setState(() {
          _startAnimation = true;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.animateLogo) {
      return _buildNormalPage();
    }

    return _buildAnimatedPage();
  }

  Widget _buildNormalPage() {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Background
        Image.asset(widget.coverImage, fit: BoxFit.cover),

        // Bottom Gradient Shadow
        _buildBottomShadow(),

        // Content
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: Dimensions.paddingSizeLarge.w,
          ),
          child: Column(
            children: [
              SizedBox(height: 60.h),

              _buildRafeekIcon(),

              const Spacer(),

              OnboardingProgressWidget(),

              SizedBox(height: 15.h),

              Text(
                widget.title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: Dimensions.fontSizeExtraLarge.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: 20.h),

              Text(
                'onboarding_description'.tr,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: Dimensions.fontSizeDefault.sp,
                  color: Colors.white,
                ),
              ),

              SizedBox(height: 140.h),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAnimatedPage() {
    final screenHeight = MediaQuery.of(context).size.height;

    const double startLogoWidth = 142.0;
    const double startLogoHeight = 120.0;

    const double endLogoWidth = 91.0;
    const double endLogoHeight = 91.0;

    final startTop = (screenHeight - startLogoHeight.h) / 2;
    final endTop = 68.h;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: _startAnimation ? 1 : 0),
      duration: const Duration(milliseconds: 1000),
      curve: Curves.easeIn,
      onEnd: () {
        if (_startAnimation) {
          widget.onAnimationFinished?.call();
        }
      },
      builder: (context, value, child) {
        final logoWidth =
            (startLogoWidth + (endLogoWidth - startLogoWidth) * value).w;

        final logoHeight =
            (startLogoHeight + (endLogoHeight - startLogoHeight) * value).h;

        final logoTop = startTop + (endTop - startTop) * value;

        return Stack(
          fit: StackFit.expand,
          children: [
            // Background image
            Opacity(
              opacity: value,
              child: Image.asset(widget.coverImage, fit: BoxFit.cover),
            ),

            // Bottom Gradient Shadow
            Opacity(opacity: value, child: _buildBottomShadow()),

            // Content
            Opacity(
              opacity: value,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: Dimensions.paddingSizeLarge.w,
                ),
                child: Column(
                  children: [
                    SizedBox(height: 68.h),

                    // Space for logo
                    SizedBox(width: 91.w, height: 91.h),

                    SizedBox(height: 430.h),

                    OnboardingProgressWidget(),

                    SizedBox(height: 15.h),

                    Text(
                      widget.title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: Dimensions.fontSizeExtraLarge.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: 20.h),

                    Text(
                      'onboarding_description'.tr,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: Dimensions.fontSizeDefault.sp,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Animated Logo
            Positioned(
              top: logoTop,
              left: 0,
              right: 0,
              child: Center(
                child: _buildRafeekIcon(
                  logoWidth: logoWidth,
                  logoHeight: logoHeight,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBottomShadow() {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      height: 280.h,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Colors.black.withValues(alpha: 0.25),
                Colors.black.withValues(alpha: 0.65),
              ],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRafeekIcon({double? logoWidth, double? logoHeight}) {
    final bool isEnglish = Get.locale?.languageCode == 'en';

    final String logo = widget.lastPage
        ? (isEnglish ? Images.darkEnLogo : Images.darkLogo)
        : (isEnglish ? Images.lightEnLogo : Images.lightLogo);

    return Image.asset(
      logo,
      width: logoWidth ?? (isEnglish ? null : 91.w),
      height: logoHeight ?? 91.h,
      fit: BoxFit.contain,
    );
  }
}
