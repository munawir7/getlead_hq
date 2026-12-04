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
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSizes.gridSpacing),
        child: Row(
          children: [
            const Icon(Icons.search_rounded, size: 16, color: AppColors.textMuted),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                AppStrings.searchResultCount(count, query),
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
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(AppSizes.radius),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: const BoxDecoration(color: AppColors.mutedSurface, shape: BoxShape.circle),
            child: const Icon(Icons.search_off_rounded, size: 28, color: AppColors.textMuted),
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
          const Text(AppStrings.noSearchResultsHint, textAlign: TextAlign.center, style: AppTextStyles.bodyMuted),
        ],
      ),
    );
  }
}
