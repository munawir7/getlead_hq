import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';

/// Skeleton loading: grey placeholder shapes in the layout of the real
/// content, with a soft light sweeping across them.
///
/// Build a skeleton from [AppSkeletonBox], [AppSkeletonCircle] and
/// [AppSkeletonCard], and wrap it once in [AppShimmer].
///
/// ```dart
/// AppShimmer(
///   child: AppSkeletonCard(child: AppSkeletonBox(width: 120, height: 14)),
/// )
/// ```
class AppShimmer extends StatefulWidget {
  final Widget child;

  const AppShimmer({super.key, required this.child});

  @override
  State<AppShimmer> createState() => _AppShimmerState();
}

class _AppShimmerState extends State<AppShimmer> with SingleTickerProviderStateMixin {
  static const Duration _period = Duration(milliseconds: 1300);

  late final AnimationController _controller = AnimationController(vsync: this, duration: _period);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // "Remove animations" in the phone's accessibility settings: plain grey.
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: AppStrings.loading,
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _controller,
          child: widget.child,
          builder: (context, child) {
            // The light band moves from left (-1) to right (+2).
            final shift = _controller.value * 3 - 1;
            return ShaderMask(
              blendMode: BlendMode.srcATop,
              shaderCallback: (bounds) => LinearGradient(
                begin: Alignment(shift - 1, 0),
                end: Alignment(shift + 1, 0),
                colors: const [
                  AppColors.skeletonBase,
                  AppColors.skeletonHighlight,
                  AppColors.skeletonBase,
                ],
                stops: const [0.25, 0.5, 0.75],
              ).createShader(bounds),
              child: child,
            );
          },
        ),
      ),
    );
  }
}

/// A grey rounded block (a line of text, a number, a button...).
/// Without [width] it fills the available width.
class AppSkeletonBox extends StatelessWidget {
  final double? width;
  final double height;
  final double radius;

  const AppSkeletonBox({super.key, this.width, this.height = 12, this.radius = 6});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.skeletonBase,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// A grey circle (avatar, status dot).
class AppSkeletonCircle extends StatelessWidget {
  final double size;

  const AppSkeletonCircle({super.key, this.size = AppSizes.avatarSmall});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(color: AppColors.skeletonBase, shape: BoxShape.circle),
    );
  }
}

/// The white bordered card the real content sits in, so the skeleton has
/// the same frame as the loaded page.
class AppSkeletonCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  const AppSkeletonCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSizes.cardPadding),
    this.radius = AppSizes.radius,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}

/// A common row: icon or avatar on the left, two lines of text beside it.
class AppSkeletonListTile extends StatelessWidget {
  final double leadingSize;
  final bool roundLeading;

  const AppSkeletonListTile({super.key, this.leadingSize = 40, this.roundLeading = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (roundLeading)
          AppSkeletonCircle(size: leadingSize)
        else
          AppSkeletonBox(width: leadingSize, height: leadingSize, radius: AppSizes.radiusMd),
        AppGap.w12,
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FractionallySizedBox(
                widthFactor: 0.7,
                child: AppSkeletonBox(height: AppSizes.skeletonText),
              ),
              AppGap.h8,
              FractionallySizedBox(
                widthFactor: 0.45,
                child: AppSkeletonBox(height: AppSizes.skeletonTextSm),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A ready-made skeleton for simple pages: [cards] cards with [rows] list
/// rows each, inside one shimmer.
class AppListSkeleton extends StatelessWidget {
  final int cards;
  final int rows;

  const AppListSkeleton({super.key, this.cards = 3, this.rows = 1});

  @override
  Widget build(BuildContext context) {
    return AppShimmer(
      child: Column(
        children: [
          for (var c = 0; c < cards; c++)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSizes.gridSpacing),
              child: AppSkeletonCard(
                child: Column(
                  children: [
                    for (var r = 0; r < rows; r++) ...[
                      if (r > 0) AppGap.h14,
                      const AppSkeletonListTile(),
                    ],
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
