import 'package:flutter/material.dart';

import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/widgets/app_badge.dart';
import 'package:getlead_hq/features/assets/domain/entities/asset_entity.dart';

extension AssetStatusX on AssetStatus {
  String get label => switch (this) {
    AssetStatus.active => AppStrings.assetActive,
    AssetStatus.inRepair => AppStrings.assetInRepair,
    AssetStatus.maintenance => AppStrings.assetMaintenance,
    AssetStatus.retired => AppStrings.assetRetired,
  };
}

class AssetStatusBadge extends StatelessWidget {
  final AssetStatus status;

  const AssetStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return switch (status) {
      AssetStatus.active => const AppBadge(
        label: AppStrings.assetActive,
        background: AppColors.completedBg,
        border: AppColors.completedBorder,
        textColor: AppColors.completedText,
      ),
      AssetStatus.inRepair => const AppBadge(
        label: AppStrings.assetInRepair,
        background: AppColors.dueTodayBg,
        border: AppColors.dueTodayBorder,
        textColor: AppColors.dueTodayText,
      ),
      AssetStatus.maintenance => const AppBadge(
        label: AppStrings.assetMaintenance,
        background: AppColors.orangeBg,
        border: AppColors.orangeBg,
        textColor: AppColors.orangeText,
      ),
      AssetStatus.retired => const AppBadge(
        label: AppStrings.assetRetired,
        background: AppColors.fieldFill,
        border: AppColors.border,
        textColor: AppColors.textMuted,
      ),
    };
  }
}

/// Soft red pill for the asset type ("printer", "mobile").
class AssetTypePill extends StatelessWidget {
  final String type;

  const AssetTypePill({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    return AppBadge(
      label: type,
      background: AppColors.overdueBg,
      border: AppColors.overdueBg,
      textColor: AppColors.primary,
    );
  }
}
