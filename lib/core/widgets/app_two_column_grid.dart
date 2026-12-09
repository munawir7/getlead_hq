import 'package:flutter/material.dart';

import 'package:getlead_hq/core/constants/app_sizes.dart';

/// Lays children out two per row with equal heights in each row.
/// Lighter than a GridView for a handful of tiles inside a scroll view.
class AppTwoColumnGrid extends StatelessWidget {
  final List<Widget> children;
  final double spacing;

  const AppTwoColumnGrid({super.key, required this.children, this.spacing = AppSizes.gridSpacing});

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += 2) {
      final hasSecond = i + 1 < children.length;
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: children[i]),
              SizedBox(width: spacing),
              Expanded(child: hasSecond ? children[i + 1] : const SizedBox()),
            ],
          ),
        ),
      );
      if (i + 2 < children.length) rows.add(SizedBox(height: spacing));
    }
    return Column(children: rows);
  }
}
