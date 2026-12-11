import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';

/// Search box with an ✕ button that appears once something is typed and
/// clears the whole text in one tap.
class AppSearchField extends StatefulWidget {
  final String hintText;
  final ValueChanged<String> onChanged;

  /// Text the box starts with: the search still applied to the list, so
  /// the box and the list agree after switching tabs and coming back.
  final String initialValue;

  const AppSearchField({
    super.key,
    required this.onChanged,
    this.hintText = AppStrings.search,
    this.initialValue = '',
  });

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  late final _controller = TextEditingController(text: widget.initialValue);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged('');
  }

  static OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppSizes.rowRadius),
    borderSide: BorderSide(color: color),
  );

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      onChanged: widget.onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: widget.hintText,
        hintStyle: AppTextStyles.bodyMuted,
        isDense: true,
        // Like the web: white box, light border, search icon in front.
        filled: true,
        fillColor: AppColors.white,
        prefixIcon: const Icon(
          Icons.search_rounded,
          size: AppSizes.iconLg,
          color: AppColors.textMuted,
        ),
        border: _border(AppColors.border),
        enabledBorder: _border(AppColors.border),
        focusedBorder: _border(AppColors.primary),
        // Rebuilds only the button as the text changes.
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: _controller,
          builder: (context, value, _) => value.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  tooltip: AppStrings.clearSearch,
                  icon: const Icon(
                    Icons.close_rounded,
                    size: AppSizes.iconLg,
                    color: AppColors.textMuted,
                  ),
                  onPressed: _clear,
                ),
        ),
      ),
    );
  }
}
