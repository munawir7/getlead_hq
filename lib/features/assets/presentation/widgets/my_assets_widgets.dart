import 'package:flutter/material.dart';

import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/utils/date_helper.dart';
import 'package:getlead_hq/core/widgets/app_skeleton.dart';
import 'package:getlead_hq/features/assets/domain/entities/asset_entity.dart';
import 'package:getlead_hq/features/assets/domain/entities/asset_summary.dart';
import 'package:getlead_hq/features/assets/presentation/widgets/asset_widgets.dart';

/// Icon and colours for an asset type ("laptop", "mobile", "ups"...).
({IconData icon, Color color, Color background}) assetTypeLook(String type) {
  final t = type.toLowerCase();
  bool has(List<String> words) => words.any(t.contains);

  if (has(['laptop', 'macbook'])) {
    return (icon: Icons.laptop_mac, color: AppColors.blueText, background: AppColors.blueBg);
  }
  if (has(['mobile', 'phone', 'tablet'])) {
    return (icon: Icons.smartphone, color: AppColors.purpleText, background: AppColors.purpleBg);
  }
  if (has(['monitor', 'screen', 'display'])) {
    return (
      icon: Icons.desktop_windows_outlined,
      color: AppColors.tealText,
      background: AppColors.tealBg,
    );
  }
  if (has(['keyboard'])) {
    return (
      icon: Icons.keyboard_outlined,
      color: AppColors.orangeText,
      background: AppColors.orangeBg,
    );
  }
  if (has(['mouse'])) {
    return (icon: Icons.mouse_outlined, color: AppColors.pinkText, background: AppColors.pinkBg);
  }
  if (has(['printer'])) {
    return (icon: Icons.print_outlined, color: AppColors.blueText, background: AppColors.blueBg);
  }
  if (has(['ups', 'power'])) {
    return (
      icon: Icons.battery_charging_full,
      color: AppColors.greenText,
      background: AppColors.greenBg,
    );
  }
  if (has(['network', 'router', 'switch', 'dongle', 'wifi'])) {
    return (icon: Icons.router_outlined, color: AppColors.tealText, background: AppColors.tealBg);
  }
  if (has(['cpu', 'computer', 'desktop'])) {
    return (
      icon: Icons.computer_outlined,
      color: AppColors.purpleText,
      background: AppColors.purpleBg,
    );
  }
  if (has(['camera'])) {
    return (
      icon: Icons.photo_camera_outlined,
      color: AppColors.orangeText,
      background: AppColors.orangeBg,
    );
  }
  if (has(['pendrive', 'drive', 'storage', 'hdd', 'ssd'])) {
    return (
      icon: Icons.sd_storage_outlined,
      color: AppColors.pinkText,
      background: AppColors.pinkBg,
    );
  }
  return (
    icon: Icons.inventory_2_outlined,
    color: AppColors.textMuted,
    background: AppColors.mutedSurface,
  );
}

/// "3 Total · 3 Active · 1 Needs care", counted from MY assets only.
class MyAssetsSummary extends StatelessWidget {
  final AssetSummary summary;

  const MyAssetsSummary({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final needsCare = summary.needsCare;

    return Row(
      children: [
        Expanded(
          child: _SummaryTile(
            value: summary.total,
            label: AppStrings.myAssetsTotal,
            icon: Icons.inventory_2_outlined,
            color: AppColors.blueText,
            background: AppColors.blueBg,
          ),
        ),
        AppGap.w8,
        Expanded(
          child: _SummaryTile(
            value: summary.active,
            label: AppStrings.myAssetsActive,
            icon: Icons.check_circle_outline,
            color: AppColors.greenText,
            background: AppColors.greenBg,
          ),
        ),
        AppGap.w8,
        Expanded(
          child: _SummaryTile(
            value: needsCare,
            label: AppStrings.myAssetsNeedsCare,
            icon: Icons.build_circle_outlined,
            color: needsCare > 0 ? AppColors.orangeText : AppColors.textMuted,
            background: needsCare > 0 ? AppColors.orangeBg : AppColors.mutedSurface,
          ),
        ),
      ],
    );
  }
}

class _SummaryTile extends StatelessWidget {
  final int value;
  final String label;
  final IconData icon;
  final Color color;
  final Color background;

  const _SummaryTile({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
    required this.background,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s10, vertical: AppSpacing.s12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.rowRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: AppSizes.iconBoxSm,
            height: AppSizes.iconBoxSm,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            ),
            child: Icon(icon, size: AppSizes.iconMd, color: color),
          ),
          AppGap.h8,
          Text('$value', style: AppTextStyles.assetStat),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(label, maxLines: 1, style: AppTextStyles.taskMeta),
          ),
        ],
      ),
    );
  }
}

/// One of my assets: type icon, name, tag and type, brand and model, the
/// date it was given to me and a warranty warning.
class MyAssetCard extends StatelessWidget {
  final AssetEntity asset;
  final VoidCallback onTap;

  const MyAssetCard({super.key, required this.asset, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final look = assetTypeLook(asset.type);
    final brandModel = [
      asset.brand,
      asset.model,
    ].whereType<String>().where((s) => s.isNotEmpty).join(' · ');
    final since = asset.assignedAt;
    final warrantyExpired = asset.isWarrantyExpired(DateTime.now());
    final radius = BorderRadius.circular(AppSizes.rowRadius);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.gridSpacing),
      child: Material(
        color: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: const BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.cardPadding),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: AppSizes.iconBoxMd,
                  height: AppSizes.iconBoxMd,
                  decoration: BoxDecoration(
                    color: look.background,
                    borderRadius: BorderRadius.circular(AppSizes.rowRadius),
                  ),
                  child: Icon(look.icon, color: look.color, size: AppSizes.iconXl),
                ),
                AppGap.w12,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              asset.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.taskTitle,
                            ),
                          ),
                          AppGap.w8,
                          AssetStatusBadge(status: asset.status),
                        ],
                      ),
                      AppGap.h4,
                      Text('${asset.tag}  ·  ${asset.type}', style: AppTextStyles.taskMeta),
                      if (brandModel.isNotEmpty) ...[
                        AppGap.h4,
                        Text(
                          brandModel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodyMuted,
                        ),
                      ],
                      if (since != null || warrantyExpired) ...[
                        AppGap.h8,
                        Wrap(
                          spacing: 12,
                          runSpacing: 4,
                          children: [
                            if (since != null)
                              _Info(
                                icon: Icons.event_available_outlined,
                                text: AppStrings.assignedSince(formatMediumDate(since)),
                                color: AppColors.textMuted,
                              ),
                            if (warrantyExpired)
                              const _Info(
                                icon: Icons.warning_amber_rounded,
                                text: AppStrings.warrantyExpired,
                                color: AppColors.orangeText,
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(left: AppSpacing.s4, top: AppSpacing.s10),
                  child: Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _Info({required this.icon, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: AppSizes.iconSm, color: color),
        AppGap.w4,
        Flexible(
          child: Text(text, style: AppTextStyles.taskMeta.copyWith(color: color)),
        ),
      ],
    );
  }
}

/// Shown when no asset is assigned to me.
class MyAssetsEmpty extends StatelessWidget {
  const MyAssetsEmpty({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s24, vertical: AppSpacing.s36),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.rowRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            width: AppSizes.emptyStateIconLg,
            height: AppSizes.emptyStateIconLg,
            decoration: const BoxDecoration(color: AppColors.overdueBg, shape: BoxShape.circle),
            child: const Icon(
              Icons.inventory_2_outlined,
              size: AppSizes.iconHero,
              color: AppColors.primary,
            ),
          ),
          AppGap.h16,
          const Text(
            AppStrings.noAssetsAssigned,
            textAlign: TextAlign.center,
            style: AppTextStyles.sectionTitle,
          ),
          AppGap.h8,
          const Text(
            AppStrings.noAssetsAssignedHint,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMuted,
          ),
        ],
      ),
    );
  }
}

/// Assets tab while loading: the three summary tiles and asset cards, in
/// the same shape as the loaded page.
class MyAssetsSkeleton extends StatelessWidget {
  const MyAssetsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Column(
        children: [
          Row(
            children: [
              for (var i = 0; i < 3; i++) ...[
                if (i > 0) AppGap.w8,
                const Expanded(
                  child: AppSkeletonCard(
                    radius: AppSizes.rowRadius,
                    padding: EdgeInsets.symmetric(
                      horizontal: AppSpacing.s10,
                      vertical: AppSpacing.s12,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppSkeletonBox(
                          width: AppSizes.iconBoxSm,
                          height: AppSizes.iconBoxSm,
                          radius: AppSizes.radiusSm,
                        ),
                        AppGap.h8,
                        AppSkeletonBox(
                          width: AppSizes.skeletonTiny,
                          height: AppSizes.skeletonNumber,
                        ),
                        AppGap.h6,
                        AppSkeletonBox(
                          width: AppSizes.skeletonShort,
                          height: AppSizes.skeletonTextSm,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
          AppGap.h16,
          for (var i = 0; i < 3; i++)
            const Padding(
              padding: EdgeInsets.only(bottom: AppSizes.gridSpacing),
              child: AppSkeletonCard(
                radius: AppSizes.rowRadius,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppSkeletonBox(
                      width: AppSizes.iconBoxMd,
                      height: AppSizes.iconBoxMd,
                      radius: AppSizes.rowRadius,
                    ),
                    AppGap.w12,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: FractionallySizedBox(
                                  alignment: Alignment.centerLeft,
                                  widthFactor: 0.75,
                                  child: AppSkeletonBox(height: AppSizes.skeletonText),
                                ),
                              ),
                              AppGap.w8,
                              AppSkeletonBox(
                                width: AppSizes.skeletonShort,
                                height: AppSizes.skeletonPill,
                                radius: AppSizes.radiusMd,
                              ),
                            ],
                          ),
                          AppGap.h8,
                          AppSkeletonBox(
                            width: AppSizes.skeletonLong,
                            height: AppSizes.skeletonTextSm,
                          ),
                          AppGap.h8,
                          AppSkeletonBox(
                            width: AppSizes.skeletonLong,
                            height: AppSizes.skeletonTextSm,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
