import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/constants/country_codes.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/widgets/app_search_field.dart';

/// "Select country": search box and the list of countries
/// (🇮🇳 India  +91 ✓). Returns the chosen country, or null.
class CountryPickerSheet extends StatefulWidget {
  final CountryCode selected;

  const CountryPickerSheet({super.key, required this.selected});

  static Future<CountryCode?> show(BuildContext context, {required CountryCode selected}) {
    return showModalBottomSheet<CountryCode>(
      context: context,
      backgroundColor: AppColors.white,
      showDragHandle: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.sectionCardRadius)),
      ),
      builder: (_) => CountryPickerSheet(selected: selected),
    );
  }

  @override
  State<CountryPickerSheet> createState() => _CountryPickerSheetState();
}

class _CountryPickerSheetState extends State<CountryPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final countries = CountryCodes.all.where((c) => c.matches(_query)).toList();
    final media = MediaQuery.of(context);

    return Padding(
      // Keeps the list above the keyboard while searching.
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: SizedBox(
        height: media.size.height * AppSizes.sheetHeightFactor,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.pagePadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(AppStrings.selectCountry, style: AppTextStyles.sectionTitle),
                  AppGap.h12,
                  AppSearchField(
                    hintText: AppStrings.searchCountry,
                    onChanged: (value) => setState(() => _query = value),
                  ),
                ],
              ),
            ),
            AppGap.h8,
            Expanded(
              child: countries.isEmpty
                  ? const Center(
                      child: Text(AppStrings.noCountryFound, style: AppTextStyles.bodyMuted),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.only(bottom: media.padding.bottom + AppSpacing.s8),
                      itemCount: countries.length,
                      itemBuilder: (context, i) {
                        final country = countries[i];
                        final isSelected = country.isoCode == widget.selected.isoCode;
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.pagePadding,
                          ),
                          leading: Text(country.flag, style: AppTextStyles.flagLarge),
                          title: Text(
                            country.name,
                            style: isSelected
                                ? AppTextStyles.bodyStrong.copyWith(color: AppColors.primary)
                                : AppTextStyles.bodyStrong,
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(country.displayCode, style: AppTextStyles.bodyMuted),
                              if (isSelected) ...[
                                AppGap.w8,
                                const Icon(
                                  Icons.check_rounded,
                                  color: AppColors.primary,
                                  size: AppSizes.iconLg,
                                ),
                              ],
                            ],
                          ),
                          selected: isSelected,
                          selectedTileColor: AppColors.fieldFill,
                          onTap: () => Navigator.of(context).pop(country),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
