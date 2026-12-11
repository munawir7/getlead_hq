import 'package:flutter/material.dart';

import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';

/// "3 tasks match "invoice"" under the filters while a search is active.
class TaskSearchCount extends StatelessWidget {
  final int count;
  final String query;

  const TaskSearchCount({super.key, required this.count, required this.query});

  @override
  Widget build(BuildContext context) =>
      _ResultLine(icon: Icons.search_rounded, text: AppStrings.searchResultCount(count, query));
}

/// "Showing 3 of 12 tasks" under the filters while a Status or Priority
/// filter is on, so the user sees the filter took effect.
class TaskFilterCount extends StatelessWidget {
  final int shown;
  final int total;

  const TaskFilterCount({super.key, required this.shown, required this.total});

  @override
  Widget build(BuildContext context) => _ResultLine(
    icon: Icons.filter_list_rounded,
    text: AppStrings.filterResultCount(shown, total),
  );
}

/// Small muted line with an icon, announced to screen readers when it changes.
class _ResultLine extends StatelessWidget {
  final IconData icon;
  final String text;

  const _ResultLine({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSizes.gridSpacing),
        child: Row(
          children: [
            Icon(icon, size: AppSizes.iconSm, color: AppColors.textMuted),
            AppGap.w6,
            Expanded(
              child: Text(
                text,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.taskMeta,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shown instead of four empty columns when a search finds nothing.
class TaskNoResults extends StatelessWidget {
  final String query;

  const TaskNoResults({super.key, required this.query});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s24, vertical: AppSpacing.s32),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.radius),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            width: AppSizes.emptyStateIcon,
            height: AppSizes.emptyStateIcon,
            decoration: const BoxDecoration(color: AppColors.mutedSurface, shape: BoxShape.circle),
            child: const Icon(
              Icons.search_off_rounded,
              size: AppSizes.icon2xl,
              color: AppColors.textMuted,
            ),
          ),
          AppGap.h16,
          Text(
            AppStrings.noSearchResults(query),
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.sectionTitle,
          ),
          AppGap.h8,
          const Text(
            AppStrings.noSearchResultsHint,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMuted,
          ),
        ],
      ),
    );
  }
}
