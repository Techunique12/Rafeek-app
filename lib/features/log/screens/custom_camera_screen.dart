import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class CustomCameraScreen extends StatefulWidget {
  const CustomCameraScreen({super.key});

  @override
  State<CustomCameraScreen> createState() => _CustomCameraScreenState();
}

class _CustomCameraScreenState extends State<CustomCameraScreen> {
  CameraController? _cameraController;

  CameraLensDirection _currentDirection = CameraLensDirection.back;

  bool _isInitialized = false;
  bool _isCapturing = false;
  bool _isSwitchingCamera = false;
  bool _isFlashOn = false;

  bool get _canUseCamera =>
      mounted &&
      _cameraController != null &&
      _cameraController!.value.isInitialized &&
      !_isCapturing &&
      !_isSwitchingCamera;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    CameraController? controller;

    try {
      final cameras = await availableCameras();

      if (!mounted) return;

      if (cameras.isEmpty) {
        setState(() => _isInitialized = false);
        return;
      }

      final selectedCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == _currentDirection,
        orElse: () => cameras.first,
      );

      _currentDirection = selectedCamera.lensDirection;

      controller = CameraController(
        selectedCamera,
        ResolutionPreset.high,
        enableAudio: false,
      );

      _cameraController = controller;

      await controller.initialize();

      if (!mounted) {
        await controller.dispose();
        return;
      }

      setState(() => _isInitialized = true);
    } catch (e, stackTrace) {
      debugPrint('Camera initialization failed: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (mounted) {
        setState(() => _isInitialized = false);
      }
    }
  }

  Future<void> _switchCamera() async {
    if (!_canUseCamera) return;

    final oldController = _cameraController;

    setState(() {
      _isSwitchingCamera = true;
      _isInitialized = false;
      _isFlashOn = false;
      _cameraController = null;
    });

    CameraController? newController;

    try {
      final cameras = await availableCameras();

      if (!mounted) {
        await oldController?.dispose();
        return;
      }

      final newDirection = _currentDirection == CameraLensDirection.back
          ? CameraLensDirection.front
          : CameraLensDirection.back;

      final matchingCameras = cameras
          .where((camera) => camera.lensDirection == newDirection)
          .toList();

      if (matchingCameras.isEmpty) {
        _cameraController = oldController;

        setState(() {
          _isInitialized = oldController?.value.isInitialized ?? false;
          _isSwitchingCamera = false;
        });

        return;
      }

      await oldController?.dispose();

      if (!mounted) return;

      final selectedCamera = matchingCameras.first;

      newController = CameraController(
        selectedCamera,
        ResolutionPreset.high,
        enableAudio: false,
      );

      _cameraController = newController;
      _currentDirection = selectedCamera.lensDirection;

      await newController.initialize();

      if (!mounted) {
        await newController.dispose();
        return;
      }

      setState(() {
        _isInitialized = true;
        _isSwitchingCamera = false;
      });
    } catch (e, stackTrace) {
      debugPrint('Failed to switch camera: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) {
        await newController?.dispose();
        return;
      }

      final controller = _cameraController;

      setState(() {
        _isInitialized = controller?.value.isInitialized ?? false;
        _isSwitchingCamera = false;
      });
    }
  }

  Future<void> _toggleFlash() async {
    if (!_canUseCamera) return;

    final controller = _cameraController!;

    try {
      final newFlashMode = _isFlashOn ? FlashMode.off : FlashMode.torch;

      await controller.setFlashMode(newFlashMode);

      if (!mounted) return;

      setState(() => _isFlashOn = !_isFlashOn);
    } catch (e) {
      debugPrint('Failed to toggle flash: $e');
    }
  }

  Future<void> _takePicture() async {
    if (!_canUseCamera) return;

    final controller = _cameraController!;

    setState(() => _isCapturing = true);

    try {
      final XFile image = await controller.takePicture();
      final file = File(image.path);

      if (!mounted) return;

      if (!await file.exists()) {
        throw Exception('Captured image file does not exist');
      }

      debugPrint('Captured image: ${file.path}');
      debugPrint('Image size: ${await file.length()} bytes');

      if (!mounted) return;

      Get.back<File>(result: file);
    } catch (e, stackTrace) {
      debugPrint('Failed to take picture: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (mounted) {
        Get.snackbar(
          'error'.tr,
          'failed_capture_image'.tr,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isCapturing = false);
      }
    }
  }

  Future<void> _pickFromGallery() async {
    if (_isCapturing || _isSwitchingCamera) return;

    try {
      final XFile? image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 95,
      );

      if (image == null || !mounted) return;

      final file = File(image.path);

      if (!await file.exists()) {
        throw Exception('Selected image file does not exist');
      }

      debugPrint('Selected image: ${file.path}');
      debugPrint('Image size: ${await file.length()} bytes');

      if (!mounted) return;

      Get.back<File>(result: file);
    } catch (e, stackTrace) {
      debugPrint('Failed to pick image: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (mounted) {
        Get.snackbar(
          'error'.tr,
          'failed_select_image'.tr,
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    }
  }

  void _closeCamera() {
    if (_isCapturing || _isSwitchingCamera) return;
    Get.back();
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized || _cameraController == null) {
      return _buildLoadingScreen();
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          _buildCameraPreview(),

          Container(color: Colors.black.withValues(alpha: 0.12)),

          const ScannerFrameOverlay(),

          SafeArea(
            child: Column(children: [_buildTopBar(), _buildInstructions()]),
          ),

          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildBottomControls(),
          ),

          if (_isSwitchingCamera || _isCapturing)
            Container(
              color: Colors.black.withValues(alpha: 0.35),
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLoadingScreen() {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Align(
              alignment: AlignmentDirectional.topStart,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildRoundButton(
                      icon: Icons.arrow_back,
                      onTap: _closeCamera,
                    ),
                    Text(
                      'scan_food'.tr,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 19.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 46.w),
                  ],
                ),
              ),
            ),
            const Center(child: CircularProgressIndicator(color: Colors.white)),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraPreview() {
    final controller = _cameraController!;
    final previewSize = controller.value.previewSize;

    if (previewSize == null) {
      return const ColoredBox(color: Colors.black);
    }

    return SizedBox.expand(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: previewSize.height,
          height: previewSize.width,
          child: CameraPreview(controller),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildRoundButton(icon: Icons.arrow_back, onTap: _closeCamera),
          Text(
            'scan_food'.tr,
            style: TextStyle(
              color: Colors.white,
              fontSize: 19.sp,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
          _buildRoundButton(
            icon: _isFlashOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
            onTap: _toggleFlash,
          ),
        ],
      ),
    );
  }

  Widget _buildInstructions() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 32.w),
      child: Column(
        children: [
          Text(
            'place_food_inside_frame'.tr,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              shadows: const [Shadow(color: Colors.black54, blurRadius: 8)],
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'food_clearly_visible'.tr,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 13.sp,
              height: 1.4,
              shadows: const [Shadow(color: Colors.black54, blurRadius: 6)],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomControls() {
    return Container(
      padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 32.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withValues(alpha: 0),
            Colors.black.withValues(alpha: 0.55),
            Colors.black.withValues(alpha: 0.85),
          ],
          stops: const [0, 0.35, 1],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          _buildBottomAction(
            icon: Icons.photo_library_outlined,
            label: 'gallery'.tr,
            onTap: _pickFromGallery,
          ),
          Transform.translate(
            offset: Offset(0, -25.h),
            child: GestureDetector(
              onTap: _takePicture,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 78.w,
                height: 78.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 4),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.25),
                      blurRadius: 12,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Center(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: _isCapturing ? 42.w : 60.w,
                    height: _isCapturing ? 42.w : 60.w,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
          ),
          _buildBottomAction(
            icon: Icons.cameraswitch_outlined,
            label: 'flip_camera'.tr,
            onTap: _switchCamera,
          ),
        ],
      ),
    );
  }

  Widget _buildRoundButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.black.withValues(alpha: 0.35),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 46.w,
          height: 46.w,
          child: Icon(icon, color: Colors.white, size: 23.sp),
        ),
      ),
    );
  }

  Widget _buildBottomAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 10.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 27.sp),
            SizedBox(height: 5.h),
            Text(
              label,
              style: TextStyle(
                color: Colors.white,
                fontSize: 11.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ScannerFrameOverlay extends StatefulWidget {
  const ScannerFrameOverlay({super.key});

  @override
  State<ScannerFrameOverlay> createState() => _ScannerFrameOverlayState();
}

class _ScannerFrameOverlayState extends State<ScannerFrameOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Center(
        child: SizedBox(
          width: 276.w,
          height: 420.h,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return CustomPaint(
                painter: ScannerFramePainter(progress: _controller.value),
              );
            },
          ),
        ),
      ),
    );
  }
}

class ScannerFramePainter extends CustomPainter {
  final double progress;

  const ScannerFramePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    const cornerLength = 60.0;
    const radius = 35.0;
    const lineExtension = 12.0;

    final cornerPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 7
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();

    // Top-left
    path.moveTo(0, cornerLength);
    path.lineTo(0, radius);
    path.quadraticBezierTo(0, 0, radius, 0);
    path.lineTo(cornerLength, 0);

    // Top-right
    path.moveTo(size.width - cornerLength, 0);
    path.lineTo(size.width - radius, 0);
    path.quadraticBezierTo(size.width, 0, size.width, radius);
    path.lineTo(size.width, cornerLength);

    // Bottom-left
    path.moveTo(0, size.height - cornerLength);
    path.lineTo(0, size.height - radius);
    path.quadraticBezierTo(0, size.height, radius, size.height);
    path.lineTo(cornerLength, size.height);

    // Bottom-right
    path.moveTo(size.width - cornerLength, size.height);
    path.lineTo(size.width - radius, size.height);
    path.quadraticBezierTo(
      size.width,
      size.height,
      size.width,
      size.height - radius,
    );
    path.lineTo(size.width, size.height - cornerLength);

    canvas.drawPath(path, cornerPaint);

    final y = progress * size.height;
    final remainingHeight = size.height - y;
    final shadowHeight = (size.height * 0.35)
        .clamp(0.0, remainingHeight)
        .toDouble();

    if (shadowHeight > 0) {
      final shadowRect = Rect.fromLTRB(2, y, size.width - 2, y + shadowHeight);

      final shadowPaint = Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0x55FFFFFF),
            Color(0x2EFFFFFF),
            Color(0x0AFFFFFF),
            Color(0x00FFFFFF),
          ],
          stops: [0, 0.25, 0.65, 1],
        ).createShader(shadowRect);

      canvas.drawRect(shadowRect, shadowPaint);
    }

    final linePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(-lineExtension, y),
      Offset(size.width + lineExtension, y),
      linePaint,
    );
  }

  @override
  bool shouldRepaint(covariant ScannerFramePainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
