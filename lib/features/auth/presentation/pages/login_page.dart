import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_assets.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_shadows.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/constants/country_codes.dart';
import 'package:getlead_hq/core/navigation/navigation.dart';
import 'package:getlead_hq/core/storage/recent_mobile_storage.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/utils/input_formatters.dart';
import 'package:getlead_hq/core/utils/name_helper.dart';
import 'package:getlead_hq/core/utils/validators.dart';
import 'package:getlead_hq/core/widgets/app_button.dart';
import 'package:getlead_hq/core/widgets/app_dialog.dart';
import 'package:getlead_hq/core/widgets/app_pin_input.dart';
import 'package:getlead_hq/core/widgets/app_snack_bar.dart';
import 'package:getlead_hq/core/widgets/app_text_field.dart';
import 'package:getlead_hq/features/auth/presentation/providers/login_provider.dart';
import 'package:getlead_hq/features/auth/presentation/widgets/country_code_button.dart';
import 'package:getlead_hq/features/auth/presentation/widgets/country_picker_sheet.dart';
import 'package:getlead_hq/features/auth/presentation/widgets/login_background.dart';
import 'package:provider/provider.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _mobileController = TextEditingController();

  String _pin = '';
  String? _pinError;
  String? _recentMobile;
  CountryCode _recentCountry = CountryCodes.india;
  CountryCode _country = CountryCodes.india;
  bool _hasFocus = false;
  int _pinResetCount = 0;

  /// Set after the first Sign In tap. From then on the fields are checked
  /// live: each error updates (or disappears) as the user types.
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _mobileController.addListener(() => setState(() {}));
    _loadRecentMobile();
  }

  Future<void> _loadRecentMobile() async {
    final storage = context.read<RecentMobileStorage>();
    final mobile = await storage.readMobile();
    final country = CountryCodes.find(isoCode: await storage.readCountry());
    if (!mounted) return;
    setState(() {
      _recentMobile = mobile;
      _recentCountry = country;
      // Start with the country used last time (India when none).
      if (_mobileController.text.isEmpty) _country = country;
    });
  }

  Future<void> _pickCountry() async {
    final picked = await CountryPickerSheet.show(context, selected: _country);
    if (picked == null || !mounted) return;
    setState(() => _country = picked);
    // A longer number than the new country allows is cut to fit.
    final text = _mobileController.text;
    if (text.length > picked.maxLength) {
      _mobileController.text = text.substring(0, picked.maxLength);
    }
    if (_submitted) _formKey.currentState?.validate();
  }

  bool get _canShowSuggestion {
    final recent = _recentMobile;
    final typed = _mobileController.text;
    return _hasFocus && recent != null && recent.startsWith(typed) && typed != recent;
  }

  @override
  void dispose() {
    _mobileController.dispose();
    super.dispose();
  }

  Future<void> _onSignIn() async {
    FocusScope.of(context).unfocus();
    setState(() => _submitted = true);

    final isFormValid = _formKey.currentState!.validate();
    final pinError = Validators.pin(_pin);
    setState(() => _pinError = pinError);
    if (!isFormValid || pinError != null) return;

    final provider = context.read<LoginProvider>();
    final success = await provider.login(
      country: _country,
      mobile: _mobileController.text,
      pin: _pin,
    );
    if (!mounted) return;

    if (success) {
      AppNavigation.goHome(context);
      // Shown on top of the home screen (the app's root overlay).
      AppSnackBar.show(
        context,
        AppStrings.welcomeBack(getFirstName(provider.staffName)),
        title: AppStrings.loginSuccessTitle,
        atTop: true,
      );
    } else {
      setState(() {
        _pin = '';
        _pinResetCount++;
      });
      await _showLoginError(provider);
    }
  }

  /// Wrong number/PIN, no internet, server down…: shown as a popup.
  /// The message is cleared once shown, so it never sticks on the page.
  Future<void> _showLoginError(LoginProvider provider) async {
    final message = provider.errorMessage;
    if (message == null) return;
    provider.clearError();
    await AppDialog.show(context, title: AppStrings.loginFailedTitle, message: message);
  }

  void _onPinChanged(String value) {
    _pin = value;
    // Live check after the first Sign In tap; before that, no error while
    // the user is still typing.
    if (_submitted) setState(() => _pinError = Validators.pin(value));
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select<LoginProvider, bool>((p) => p.isLoading);

    // Same design as the web login: soft gradient background with
    // decorative circles, and the form inside a white rounded card.
    return Scaffold(
      body: LoginBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.loginOuterPadding),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: AppSizes.cardMaxWidth),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.loginCardPadding,
                    vertical: AppSizes.loginCardPadding + AppSpacing.s8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(AppSizes.loginCardRadius),
                    boxShadow: AppShadows.loginCard,
                  ),
                  child: _buildForm(isLoading),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm(bool isLoading) {
    return Form(
      key: _formKey,
      autovalidateMode: _submitted ? AutovalidateMode.always : AutovalidateMode.disabled,
      child: Column(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.loginLogoWidth),
            child: Image.asset(
              AppAssets.logoFull,
              fit: BoxFit.contain,
              semanticLabel: AppStrings.company,
              errorBuilder: (_, _, _) =>
                  const Text(AppStrings.appName, style: AppTextStyles.pageTitle),
            ),
          ),
          AppGap.h24,
          const Text(
            AppStrings.tagline,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMuted,
          ),
          AppGap.h32,
          Focus(
            onFocusChange: (value) => setState(() => _hasFocus = value),
            child: AppTextField(
              controller: _mobileController,
              label: AppStrings.mobileLabel,
              hint: AppStrings.mobilHint,
              prefixIcon: CountryCodeButton(country: _country, onTap: _pickCountry),
              keyboardType: TextInputType.phone,
              maxLength: _country.maxLength,
              inputFormatters: InputFormatters.digitsOnly,
              textInputAction: TextInputAction.next,
              validator: (value) => Validators.mobile(value, country: _country),
            ),
          ),
          if (_canShowSuggestion)
            TextFieldTapRegion(
              child: Card(
                color: AppColors.white,
                child: ListTile(
                  leading: const Icon(Icons.history),
                  title: Text('${_recentCountry.displayCode} ${_recentMobile!}'),
                  subtitle: const Text(AppStrings.lastUsed),
                  onTap: () {
                    setState(() => _country = _recentCountry);
                    _mobileController.text = _recentMobile!;
                    _mobileController.selection = TextSelection.collapsed(
                      offset: _recentMobile!.length,
                    );
                  },
                ),
              ),
            ),
          AppGap.h24,
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(AppStrings.pinLabel, style: AppTextStyles.label),
          ),
          AppGap.h12,
          AppPinInput(
            key: ValueKey(_pinResetCount),
            errorText: _pinError,
            onChanged: _onPinChanged,
          ),
          AppGap.h24,
          AppButton(
            label: AppStrings.signIn,
            trailingIcon: Icons.arrow_forward,
            isLoading: isLoading,
            onPressed: _onSignIn,
          ),
          AppGap.h32,
          const Divider(color: AppColors.border, height: AppSizes.divider),
          AppGap.h24,
          const Text(
            AppStrings.company,
            textAlign: TextAlign.center,
            style: AppTextStyles.footerTitle,
          ),
        ],
      ),
    );
  }
}
