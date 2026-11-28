import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Opens the camera and returns the first QR value it reads (or null when
/// the user goes back).
Future<String?> scanQrCode(BuildContext context) {
  return Navigator.of(context).push<String>(
    MaterialPageRoute(builder: (_) => const QrScannerPage()),
  );
}

class QrScannerPage extends StatefulWidget {
  const QrScannerPage({super.key});

  @override
  State<QrScannerPage> createState() => _QrScannerPageState();
}

class _QrScannerPageState extends State<QrScannerPage> {
  static const double _frameSize = 240;

  final MobileScannerController _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    detectionSpeed: DetectionSpeed.noDuplicates,
  );

  bool _handled = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_handled) return;
    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;
      if (value != null && value.trim().isNotEmpty) {
        _handled = true; // only the first code counts
        Navigator.of(context).pop(value);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.dark,
      appBar: AppBar(
        backgroundColor: AppColors.dark,
        foregroundColor: AppColors.white,
        title: const Text(AppStrings.scanQr),
        actions: [
          ValueListenableBuilder<MobileScannerState>(
            valueListenable: _controller,
            builder: (context, state, _) {
              if (state.torchState == TorchState.unavailable) return const SizedBox.shrink();
              final isOn = state.torchState == TorchState.on;
              return IconButton(
                tooltip: AppStrings.torch,
                icon: Icon(isOn ? Icons.flash_on : Icons.flash_off),
                onPressed: _controller.toggleTorch,
              );
            },
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
            errorBuilder: (context, error) => _CameraError(error: error),
          ),
          // Square frame to aim at the label.
          IgnorePointer(
            child: Center(
              child: Container(
                width: _frameSize,
                height: _frameSize,
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.white, width: 3),
                  borderRadius: BorderRadius.circular(AppSizes.sectionCardRadius),
                ),
              ),
            ),
          ),
          const Positioned(
            left: AppSizes.pagePadding,
            right: AppSizes.pagePadding,
            bottom: AppSizes.pagePadding * 2,
            child: Text(
              AppStrings.scanHint,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.white, fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _CameraError extends StatelessWidget {
  final MobileScannerException error;

  const _CameraError({required this.error});

  @override
  Widget build(BuildContext context) {
    final denied = error.errorCode == MobileScannerErrorCode.permissionDenied;
    return Container(
      color: AppColors.dark,
      padding: const EdgeInsets.all(AppSizes.pagePadding),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(denied ? Icons.no_photography_outlined : Icons.error_outline,
              color: AppColors.white, size: AppSizes.iconChip),
          AppGap.h12,
          Text(
            denied ? AppStrings.cameraPermissionNeeded : AppStrings.cameraUnavailable,
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(color: AppColors.white),
          ),
        ],
      ),
    );
  }
}
