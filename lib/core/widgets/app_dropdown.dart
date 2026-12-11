import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';

class AppDropdown<T> extends StatefulWidget {
  const AppDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.fillColor = AppColors.fieldFill,
    this.uppercaseLabel = true,
  });

  /// Background of the closed dropdown box.
  final Color fillColor;

  /// "PRIORITY" or "Priority" (web form style).
  final bool uppercaseLabel;

  final String label;
  final T value;
  final Map<T, String> items;
  final ValueChanged<T>? onChanged;
  @override
  State<AppDropdown<T>> createState() => _AppDropdownState<T>();
}

class _AppDropdownState<T> extends State<AppDropdown<T>> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.uppercaseLabel ? widget.label.toUpperCase() : widget.label,
          style: widget.uppercaseLabel ? AppTextStyles.label : AppTextStyles.fieldLabel,
        ),
        AppGap.h8,
        LayoutBuilder(
          builder: (context, constraints) {
            return MenuAnchor(
              onOpen: () => setState(() => _open = true),
              onClose: () => setState(() => _open = false),
              alignmentOffset: const Offset(0, AppSpacing.s4),
              style: MenuStyle(
                backgroundColor: const WidgetStatePropertyAll(AppColors.white),
                surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
                minimumSize: WidgetStatePropertyAll(Size(constraints.maxWidth, 0)),
                maximumSize: WidgetStatePropertyAll(Size(constraints.maxWidth, double.infinity)),
              ),
              menuChildren: widget.items.entries
                  .map(
                    (e) => MenuItemButton(
                      onPressed: () {
                        if (e.key != widget.value) widget.onChanged?.call(e.key);
                      },
                      child: Text(e.value, style: AppTextStyles.input),
                    ),
                  )
                  .toList(),
              builder: (context, controller, _) {
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: widget.onChanged == null
                      ? null
                      : () => controller.isOpen ? controller.close() : controller.open(),
                  child: Container(
                    height: AppSizes.fieldHeight,
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
                    decoration: BoxDecoration(
                      color: widget.fillColor,
                      borderRadius: BorderRadius.circular(AppSizes.radius),
                      border: Border.all(
                        color: _open ? AppColors.primary : AppColors.border,
                        width: _open ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(widget.items[widget.value] ?? '', style: AppTextStyles.input),
                        ),
                        const Icon(Icons.keyboard_arrow_down),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}
