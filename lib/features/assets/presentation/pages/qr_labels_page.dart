import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_bar.dart';
import '../../../../core/widgets/app_empty_view.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_compact_dropdown.dart';
import '../../../../core/widgets/app_filter_dropdown.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../../../core/widgets/app_pagination.dart';
import '../providers/qr_provider.dart';
import '../widgets/qr_widgets.dart';

/// All printed QR labels. Printing stays on the web; on the phone a label
/// can be viewed large, opened or mapped.
class QrLabelsPage extends StatefulWidget {
  const QrLabelsPage({super.key});

  @override
  State<QrLabelsPage> createState() => _QrLabelsPageState();
}

class _QrLabelsPageState extends State<QrLabelsPage> {
  // Medium is the default, like the web.
  QrLabelSize _size = QrLabelSize.medium;
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final qr = context.read<QrProvider>();
      qr.load(silent: qr.hasLoaded);
    });
  }

  @override
  Widget build(BuildContext context) {
    final qr = context.watch<QrProvider>();

    return Scaffold(
      appBar: const AppAppBar(title: AppStrings.qrLabels),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.pagePadding, AppSizes.pagePadding / 2, AppSizes.pagePadding, AppSizes.gridSpacing),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppStrings.qrCodesCount(qr.totalLabels),
                    style: AppTextStyles.sectionTitle,
                  ),
                  AppGap.h12,
                  Row(
                    children: [
                      Expanded(
                        child: AppFilterDropdown<bool>(
                          allLabel: AppStrings.allLabels,
                          value: qr.mappedFilter,
                          options: const {true: AppStrings.mapped, false: AppStrings.unmapped},
                          onChanged: context.read<QrProvider>().setMappedFilter,
                        ),
                      ),
                      AppGap.w8,
                      Expanded(
                        child: AppCompactDropdown<QrLabelSize>(
                          value: _size,
                          options: {for (final s in QrLabelSize.values) s: s.label},
                          onChanged: (size) => setState(() => _size = size),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(child: _grid(qr)),
          ],
        ),
      ),
    );
  }

  Widget _grid(QrProvider qr) {
    if (qr.isLoading && !qr.hasLoaded) return const AppFullScreenLoader();
    final error = qr.error;
    if (error != null && !qr.hasLoaded) {
      return SingleChildScrollView(child: AppErrorView(message: error, onRetry: qr.load));
    }
    // Like the web: 50 labels per page with page buttons under the grid.
    final labels = qr.pageLabels;
    if (labels.isEmpty) {
      return const AppEmptyView(icon: Icons.qr_code_2, message: AppStrings.noMappings);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxWidth - AppSizes.pagePadding * 2;
        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: qr.load,
          child: CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.pagePadding),
                // Small / Medium / Large = 4 / 3 / 2 labels per row on any
                // phone (more on tablets).
                sliver: SliverGrid.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: _size.columnsFor(available),
                    mainAxisSpacing: AppSizes.gridSpacing,
                    crossAxisSpacing: AppSizes.gridSpacing,
                    childAspectRatio: 0.82,
                  ),
                  itemCount: labels.length,
                  itemBuilder: (context, index) {
                    final label = labels[index];
                    return QrLabelTile(
                      key: ValueKey(label.code),
                      label: label,
                      onTap: () => showQrLabelSheet(context, label),
                    );
                  },
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(AppSizes.pagePadding),
                sliver: SliverToBoxAdapter(
                  child: AppPagination(
                    page: qr.page,
                    pageCount: qr.pageCount,
                    onPageSelected: _goToPage,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Shows another page and starts it from the top, like a web page change.
  void _goToPage(int page) {
    context.read<QrProvider>().setPage(page);
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
  }
}
