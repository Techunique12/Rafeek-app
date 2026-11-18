import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ScreenUtilWrapper extends StatelessWidget {
  final Widget child;

  const ScreenUtilWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final size = mediaQuery.size;

    // Reconfigure ScreenUtil whenever this widget rebuilds.
    ScreenUtil.configure(
      data: mediaQuery,
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
    );

    return KeyedSubtree(
      key: ValueKey('${size.width}x${size.height}'),
      child: child,
    );
  }
}
