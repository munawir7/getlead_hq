import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_button.dart';
import '../../domain/entities/qr_label_entity.dart';
import '../qr_flows.dart';

/// Label size options, like the web QR Labels page.
/// On the phone they set how many labels fit in one row.
enum QrLabelSize {
  small(AppStrings.labelSmall, minColumns: 4, targetWidth: 80),
  medium(AppStrings.labelMedium, minColumns: 3, targetWidth: 110),
  large(AppStrings.labelLarge, minColumns: 2, targetWidth: 150);

  final String label;

  /// Columns on any phone, so the three sizes always look different
  /// (4 / 3 / 2), whatever the screen width.
  final int minColumns;

  /// Wanted tile width; wide screens (tablets) fit more columns.
  final double targetWidth;

  const QrLabelSize(this.label, {required this.minColumns, required this.targetWidth});

  int columnsFor(double availableWidth) =>
      math.max(minColumns, (availableWidth / targetWidth).floor());
}

/// One label in the QR Labels grid: code image with the code below it.
/// The small dot in the corner is decoration only (as on the web).
class QrLabelTile extends StatelessWidget {
  final QrLabelEntity label;
  final VoidCallback onTap;

  const QrLabelTile({super.key, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.rowRadius),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.rowRadius),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 12, 10, 8),
              child: Column(
                children: [
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, c) => QrImageView(
                        data: label.code,
                        size: c.biggest.shortestSide,
                        padding: EdgeInsets.zero,
                      ),
                    ),
                  ),
                  AppGap.h6,
                  // Shrinks to fit narrow "Small" tiles instead of being cut.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label.code,
                      maxLines: 1,
                      style: AppTextStyles.bodyStrong.copyWith(fontSize: 12, letterSpacing: 0.6),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 6,
              right: 6,
              child: Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(color: AppColors.border, shape: BoxShape.circle),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Large label with its mapping and the next action
/// ("Open asset" or "Map to an asset").
Future<void> showQrLabelSheet(BuildContext context, QrLabelEntity label) {
  const qrSize = 200.0;

  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: AppColors.white,
    builder: (sheetContext) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.pagePadding, 0, AppSizes.pagePadding, AppSizes.pagePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: QrImageView(data: label.code, size: qrSize, padding: EdgeInsets.zero)),
            AppGap.h12,
            Text(label.code, textAlign: TextAlign.center, style: AppTextStyles.question),
            AppGap.h8,
            Text(
              label.isMapped
                  ? '${label.assetTag} — ${label.assetName}'
                  : AppStrings.labelNotMapped(label.code),
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMuted,
            ),
            AppGap.h24,
            if (label.isMapped)
              AppButton(
                label: AppStrings.openAsset,
                trailingIcon: Icons.arrow_forward,
                backgroundColor: AppColors.primary,
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  QrFlows.openAsset(context, label.assetId!);
                },
              )
            else
              AppButton(
                label: AppStrings.mapToAsset,
                trailingIcon: Icons.link,
                backgroundColor: AppColors.primary,
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  QrFlows.chooseAssetAndMap(context, label.code);
                },
              ),
          ],
        ),
      ),
    ),
  );
}
