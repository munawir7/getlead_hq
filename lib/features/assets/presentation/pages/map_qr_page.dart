import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/app_bar.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_empty_view.dart';
import '../../../../core/widgets/app_error_view.dart';
import '../../../../core/widgets/app_loader.dart';
import '../../domain/entities/qr_label_entity.dart';
import '../providers/qr_provider.dart';
import '../qr_flows.dart';

/// Which label belongs to which asset, plus "Scan & Map".
class MapQrPage extends StatefulWidget {
  const MapQrPage({super.key});

  @override
  State<MapQrPage> createState() => _MapQrPageState();
}

class _MapQrPageState extends State<MapQrPage> {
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
      appBar: const AppAppBar(title: AppStrings.mapQrTitle),
      body: SafeArea(child: _list(qr)),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.pagePadding),
          child: AppButton(
            label: AppStrings.scanAndMap,
            trailingIcon: Icons.qr_code_scanner,
            backgroundColor: AppColors.primary,
            isLoading: qr.isWorking,
            onPressed: () => QrFlows.scanThenChooseAsset(context),
          ),
        ),
      ),
    );
  }

  Widget _list(QrProvider qr) {
    if (qr.isLoading && !qr.hasLoaded) return const AppFullScreenLoader();
    final error = qr.error;
    if (error != null && !qr.hasLoaded) {
      return SingleChildScrollView(child: AppErrorView(message: error, onRetry: qr.load));
    }

    final mappings = qr.mappings;
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: qr.load,
      child: mappings.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [AppEmptyView(icon: Icons.link_off, message: AppStrings.noMappings)],
            )
          : ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppSizes.pagePadding),
              itemCount: mappings.length,
              itemBuilder: (context, index) => _MappingCard(label: mappings[index]),
            ),
    );
  }
}

/// "GL-0007 → AST-012 · CANON G2010 PRINTER"
class _MappingCard extends StatelessWidget {
  static const double _qrSize = 48;

  final QrLabelEntity label;

  const _MappingCard({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.gridSpacing),
      child: Material(
        color: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.rowRadius),
          side: const BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          onTap: () => QrFlows.openAsset(context, label.assetId!),
          borderRadius: BorderRadius.circular(AppSizes.rowRadius),
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.cardPadding),
            child: Row(
              children: [
                QrImageView(data: label.code, size: _qrSize, padding: EdgeInsets.zero),
                AppGap.w16,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label.code, style: AppTextStyles.bodyStrong),
                      AppGap.h4,
                      Text(
                        '${label.assetTag} · ${label.assetName}',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.taskMeta,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.textMuted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
