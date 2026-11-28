import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_snack_bar.dart';
import '../domain/entities/asset_entity.dart';
import 'pages/asset_detail_page.dart';
import 'pages/asset_list_page.dart';
import 'pages/qr_scanner_page.dart';
import 'providers/qr_provider.dart';

/// User journeys that combine the camera, the asset list and QR mapping.
/// Kept in one place so every button (dashboard, detail page, Map QR page)
/// behaves the same way.
abstract final class QrFlows {
  /// "Scan QR": opens the asset on the label, or offers to map the label.
  static Future<void> scanAndOpen(BuildContext context) async {
    final raw = await scanQrCode(context);
    if (raw == null || !context.mounted) return;

    final qr = context.read<QrProvider>();
    final result = await qr.find(raw);
    if (!context.mounted) return;
    if (result == null) {
      AppSnackBar.show(context, qr.actionError ?? AppStrings.unknowError, isError: true);
      return;
    }

    final asset = result.asset;
    if (asset != null) {
      await openAsset(context, asset.id);
    } else {
      await _offerMapping(context, result.code);
    }
  }

  /// "Map a QR code" on an asset page: scan a label for this asset.
  static Future<bool> scanAndMapTo(BuildContext context, AssetEntity asset) async {
    final raw = await scanQrCode(context);
    if (raw == null || !context.mounted) return false;
    return _map(context, raw, asset);
  }

  /// "Scan & Map": scan a label, then choose which asset it belongs to.
  static Future<void> scanThenChooseAsset(BuildContext context) async {
    final raw = await scanQrCode(context);
    if (raw == null || !context.mounted) return;
    await chooseAssetAndMap(context, raw);
  }

  /// Opens the asset list in "choose" mode and maps [rawScan] to the pick.
  static Future<bool> chooseAssetAndMap(BuildContext context, String rawScan) async {
    final asset = await Navigator.of(context).push<AssetEntity>(
      MaterialPageRoute(builder: (_) => const AssetListPage(pickMode: true)),
    );
    if (asset == null || !context.mounted) return false;
    return _map(context, rawScan, asset);
  }

  static Future<void> openAsset(BuildContext context, int assetId) {
    return Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AssetDetailPage(assetId: assetId)),
    );
  }

  static Future<bool> _map(BuildContext context, String rawScan, AssetEntity asset) async {
    final qr = context.read<QrProvider>();
    final code = await qr.mapQr(rawScan: rawScan, asset: asset);
    if (!context.mounted) return code != null;

    if (code == null) {
      AppSnackBar.show(context, qr.actionError ?? AppStrings.unknowError, isError: true);
      return false;
    }
    AppSnackBar.show(context, AppStrings.qrMappedTo(code, asset.tag));
    return true;
  }

  static Future<void> _offerMapping(BuildContext context, String code) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppColors.white,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.pagePadding, 0, AppSizes.pagePadding, AppSizes.pagePadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.qr_code_2, size: AppSizes.avatarLarge, color: AppColors.textMuted),
              AppGap.h12,
              Text(code, textAlign: TextAlign.center, style: AppTextStyles.question),
              AppGap.h8,
              Text(
                AppStrings.labelNotMapped(code),
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMuted,
              ),
              AppGap.h24,
              AppButton(
                label: AppStrings.mapToAsset,
                trailingIcon: Icons.link,
                backgroundColor: AppColors.primary,
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  chooseAssetAndMap(context, code);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
