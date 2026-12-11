import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/security/secure_screen.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/utils/input_formatters.dart';
import 'package:getlead_hq/core/widgets/app_button.dart';
import 'package:getlead_hq/core/widgets/app_snack_bar.dart';
import 'package:getlead_hq/features/staff/presentation/providers/staff_profile_provider.dart';
import 'package:provider/provider.dart';

/// Opens the web-style "Change Password" popup (new 4-digit login PIN).
/// Shows a success message when the PIN was updated.
Future<void> showChangePinDialog(BuildContext context) async {
  final updated = await showDialog<bool>(
    context: context,
    // No screenshots while the new PIN is typed.
    builder: (_) => const SecureScreen(child: ChangePinDialog()),
  );
  if (updated == true && context.mounted) {
    AppSnackBar.show(context, AppStrings.pinUpdated);
  }
}

class ChangePinDialog extends StatefulWidget {
  const ChangePinDialog({super.key});

  @override
  State<ChangePinDialog> createState() => _ChangePinDialogState();
}

class _ChangePinDialogState extends State<ChangePinDialog> {
  final _newPin = TextEditingController();
  final _confirmPin = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<StaffProfileProvider>().clearPinError();
    });
  }

  @override
  void dispose() {
    _newPin.dispose();
    _confirmPin.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final ok = await context.read<StaffProfileProvider>().changePin(
      newPin: _newPin.text,
      confirmPin: _confirmPin.text,
    );
    if (ok && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StaffProfileProvider>();
    final error = provider.pinError;
    final busy = provider.isChangingPin;

    return Dialog(
      backgroundColor: AppColors.white,
      insetPadding: const EdgeInsets.all(AppSizes.pagePadding),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.sectionCardRadius),
      ),
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header: title + close
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSizes.pagePadding,
                AppSpacing.s12,
                AppSpacing.s8,
                AppSpacing.s12,
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(AppStrings.changePin, style: AppTextStyles.dialogTitle),
                  ),
                  IconButton(
                    tooltip: AppStrings.cancel,
                    icon: const Icon(Icons.close, color: AppColors.textMuted),
                    onPressed: busy ? null : () => Navigator.of(context).pop(false),
                  ),
                ],
              ),
            ),
            const Divider(color: AppColors.border, height: AppSizes.divider),
            // Body: the two PIN fields
            Padding(
              padding: const EdgeInsets.all(AppSizes.pagePadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(AppStrings.newPinLabel, style: AppTextStyles.body),
                  AppGap.h8,
                  _PinField(controller: _newPin, enabled: !busy, autofocus: true),
                  AppGap.h8,
                  const Text(AppStrings.pinHelp, style: AppTextStyles.bodyMuted),
                  AppGap.h16,
                  const Text(AppStrings.confirmPinLabel, style: AppTextStyles.body),
                  AppGap.h8,
                  _PinField(controller: _confirmPin, enabled: !busy, onSubmitted: (_) => _submit()),
                  if (error != null) ...[
                    AppGap.h12,
                    Text(error, style: AppTextStyles.body.copyWith(color: AppColors.error)),
                  ],
                ],
              ),
            ),
            // Footer: grey band with Cancel / Update PIN, like the web
            Container(
              color: AppColors.mutedSurface,
              padding: const EdgeInsets.all(AppSizes.pagePadding),
              // Buttons share the width so both always fit on small phones.
              child: Row(
                children: [
                  Expanded(
                    child: AppSecondaryButton(
                      label: AppStrings.cancel,
                      onPressed: busy ? null : () => Navigator.of(context).pop(false),
                    ),
                  ),
                  AppGap.w8,
                  Expanded(
                    child: AppButton(
                      expanded: false,
                      label: AppStrings.updatePin,
                      backgroundColor: AppColors.primary,
                      isLoading: busy,
                      onPressed: _submit,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Hidden 4-digit field, numbers only.
class _PinField extends StatelessWidget {
  final TextEditingController controller;
  final bool enabled;
  final bool autofocus;
  final ValueChanged<String>? onSubmitted;

  const _PinField({
    required this.controller,
    required this.enabled,
    this.autofocus = false,
    this.onSubmitted,
  });

  static OutlineInputBorder _border(Color color, [double width = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppSizes.rowRadius - 4),
    borderSide: BorderSide(color: color, width: width),
  );

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      enabled: enabled,
      autofocus: autofocus,
      obscureText: true,
      obscuringCharacter: '•',
      enableSuggestions: false,
      enableIMEPersonalizedLearning: false,
      autocorrect: false,
      keyboardType: TextInputType.number,
      inputFormatters: InputFormatters.digitsOnly,
      maxLength: 4,
      textInputAction: onSubmitted == null ? TextInputAction.next : TextInputAction.done,
      onSubmitted: onSubmitted,
      style: AppTextStyles.input.copyWith(letterSpacing: 4),
      decoration: InputDecoration(
        hintText: AppStrings.pinHint,
        hintStyle: AppTextStyles.hint,
        counterText: '',
        filled: true,
        fillColor: AppColors.inputFill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s16,
          vertical: AppSpacing.s16,
        ),
        enabledBorder: _border(AppColors.border),
        disabledBorder: _border(AppColors.border),
        focusedBorder: _border(AppColors.primary, 1.5),
      ),
    );
  }
}
