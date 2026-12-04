import 'package:flutter/material.dart';

import 'package:getlead_hq/core/utils/validators.dart';
import 'package:provider/provider.dart';


import 'package:getlead_hq/core/constants/app_assets.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/widgets/app_pin_input.dart';
import 'package:getlead_hq/core/widgets/app_text_field.dart';
import 'package:getlead_hq/core/widgets/app_button.dart';
import 'package:getlead_hq/features/auth/presentation/providers/login_provider.dart';
import 'package:getlead_hq/core/storage/recent_mobile_storage.dart';
import 'package:getlead_hq/core/navigation/app_navigator.dart';
import 'package:getlead_hq/features/auth/presentation/widgets/login_background.dart';


class LoginPage extends StatefulWidget{
  const LoginPage({super.key});

  @override  
  State<LoginPage> createState() => _LoginPageState();
}

 class _LoginPageState extends State<LoginPage>{
  final _formKey = GlobalKey<FormState>();
  final _mobileController = TextEditingController();
  
  String _pin = '';
  String? _pinError;
  String? _recentMobile;
  bool _hasFocus = false;
  int _pinResetCount = 0;
  @override 
  void initState(){
    super.initState();
    _mobileController.addListener(() => setState(() {}));
    _loadRecentMobile();
  }

  Future<void> _loadRecentMobile() async{
    final mobile = await context.read<RecentMobileStorage>().readMobile();
    if (!mounted) return;
    setState(() => _recentMobile = mobile);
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

    final isFormValid = _formKey.currentState!.validate();
    final pinError = Validators.pin(_pin);
    setState(()  =>_pinError = pinError
    );
    if (!isFormValid || pinError != null) return;

    final provider = context.read<LoginProvider>();
    final success = await provider.login(
      mobile: _mobileController.text.trim(),
      pin: _pin);
      if (!mounted) return;

      if (success) {
        Navigator.of(context).pushReplacementNamed(AppRoutes.home);

      } else {
        setState(() {
          _pin = '';
          _pinResetCount++;
        });
      }
   }

   @override
   Widget build(BuildContext context){
    final isLoading = context.select<LoginProvider, bool>((p) => p.isLoading);
    final errorMessage = context.select<LoginProvider, String?>((p) => p.errorMessage);
    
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
                    vertical: AppSizes.loginCardPadding + 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(AppSizes.loginCardRadius),
                    boxShadow: const [
                      BoxShadow(color: AppColors.shadow, blurRadius: 30, offset: Offset(0, 10)),
                    ],
                  ),
                  child: _buildForm(isLoading, errorMessage),
                ),
              ),
            ),
          ),
        ),
      ),
    );
   }

   Widget _buildForm(bool isLoading, String? errorMessage) {
    return Form(
              key: _formKey,
              child: Column(
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: AppSizes.loginLogoWidth),
                    child: Image.asset(
                      AppAssets.logoFull,
                      fit: BoxFit.contain,
                      semanticLabel: AppStrings.company,
                      errorBuilder: (_, _, _) => const Text(AppStrings.appName, style: AppTextStyles.pageTitle),
                    ),
                  ),
                  AppGap.h24,
                  const Text(
                    AppStrings.tagline,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMuted,
                  ),
                  if (errorMessage != null) ...[
                    AppGap.h24,
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.overdueBg,
                        border: Border.all(color: AppColors.primary),
                        borderRadius: BorderRadius.circular(AppSizes.rowRadius),
                      ),
                      child: Text(
                        errorMessage,
                        style: AppTextStyles.body.copyWith(color: AppColors.primary),
                      ),
                    ),
                  ],
                  AppGap.h32,
                  Focus(
                    onFocusChange: (value) => setState(() => _hasFocus = value),
                    child: AppTextField(
                      controller: _mobileController,
                      label: AppStrings.mobileLabel,
                      hint: AppStrings.mobilHint,
                      prefixIcon: const Icon(Icons.smartphone_outlined, color: AppColors.textMuted),
                      keyboardType: TextInputType.phone,
                      maxLength: 10,
                      inputFormatters: InputFormatters.digitsOnly,
                      textInputAction: TextInputAction.next,
                      validator: Validators.mobile,
                    ),
                  ),
                  if (_canShowSuggestion)
                    TextFieldTapRegion(
                      child: Card(
                        color: AppColors.white,
                        child: ListTile(
                          leading: const Icon(Icons.history),
                          title: Text(_recentMobile!),
                          subtitle: const Text(AppStrings.lastUsed),
                          onTap: () {
                            _mobileController.text = _recentMobile!;
                            _mobileController.selection =
                                TextSelection.collapsed(offset: _recentMobile!.length);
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
                    onChanged: (value) {
                      _pin = value;
                      if (errorMessage != null) context.read<LoginProvider>().clearError();
                    },
                  ),
                  AppGap.h24,
                  AppButton(
                    label: AppStrings.signIn,
                    trailingIcon: Icons.arrow_forward,
                    isLoading: isLoading,
                    onPressed: _onSignIn,
                  ),
                  AppGap.h32,
                  const Divider(color: AppColors.border, height: 1),
                  AppGap.h24,
                  const Text(
                    AppStrings.company,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.footerTitle,
                  ),
                  AppGap.h4,
                  const Text(
                    AppStrings.companyTag,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMuted,
                  ),
                ],
              ),
            );
   }
 }