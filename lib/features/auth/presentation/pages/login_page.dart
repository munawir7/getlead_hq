import 'package:flutter/material.dart';

import 'package:getlead_hq/core/utils/validators.dart';
import 'package:provider/provider.dart';


import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/widgets/app_pin_input.dart';
import 'package:getlead_hq/core/widgets/app_text_field.dart';
import 'package:getlead_hq/core/widgets/app_button.dart';
import 'package:getlead_hq/features/auth/presentation/providers/login_provider.dart';
import 'package:getlead_hq/core/storage/recent_mobile_storage.dart';
import 'package:getlead_hq/features/home/presentation/pages/home_page.dart';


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
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_)=> HomePage())
        );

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
    
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(Icons.bolt, color: Colors.white, size: 36,),

                  ),
                  SizedBox(height: 20,),
                  Text.rich(
                    TextSpan(
                      text: 'Getlead ',
                      children: [
                      TextSpan(
                        text: 'HQ',
                        style: TextStyle(color: AppColors.primary),
                      ),]
                      ),
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                      ),
                      SizedBox(height: 8,),
                      Text('Sign in to your workspace',
                      style: TextStyle(color: Colors.black54)
                      ),
                      if (errorMessage != null)...[
                        SizedBox(height: 24,),
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.08),
                            border: Border.all(color: AppColors.primary),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(errorMessage, style: TextStyle(color: AppColors.primary),),
                        )
                      ],
                      SizedBox(height: 32,),
                      Focus(
                        onFocusChange: (value) => setState(() => _hasFocus =value),
                       
                        child: AppTextField(
                          controller: _mobileController, 
                          label: 'Mobile Number',
                          hint: 'Enter your mobile number',
                          prefixIcon: Icon(Icons.phone_android),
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
                          child: ListTile(
                            leading: Icon(Icons.history),
                            title: Text(_recentMobile!),
                            subtitle: Text('Last used'),
                            onTap: () {
                              _mobileController.text = _recentMobile!;
                              _mobileController.selection = TextSelection.collapsed(offset: _recentMobile!.length);
                            },
                          ),
                        )),
                        SizedBox(height: 24,),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            '4-DIGIT PIN',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        SizedBox(height: 12,),
                        AppPinInput(
                          errorText: _pinError,
                          onChanged: (value) {
                            _pin = value;
                            if (errorMessage != null) context.read<LoginProvider>().clearError();
                          },
                          key: ValueKey(_pinResetCount),
                          ),
                          SizedBox(height: 24,),
                          AppButton(
                            label: 'Sign In', 
                            trailingIcon: Icons.arrow_forward,
                            isLoading: isLoading,
                            onPressed: _onSignIn),
                            SizedBox(height: 24,),
                            Text(
                              'Getlead Analytics Pvt Ltd',
                              style: TextStyle(fontWeight: FontWeight.w600),

                            ),
                            SizedBox(height: 4,),
                            Text(
                              'Your teams command center',
                              style: TextStyle(color: Colors.black54),
                            )
                ],
              ),
            ),
          ),
        )
        ),
    );
   }
 }