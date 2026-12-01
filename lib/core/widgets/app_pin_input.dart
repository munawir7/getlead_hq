import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_colors.dart';
import '../theme/app_text_styles.dart';

class AppPinInput extends StatefulWidget {
  final int length;
  final bool obscure;
  final ValueChanged<String> onChanged;
  final String? errorText;

  const AppPinInput({
    super.key,
    required this.onChanged,
    this.length = 4,
    this.obscure = true,
    this.errorText,
  });

  @override
  State<AppPinInput> createState() => _AppPinInputState();
}

class _AppPinInputState extends State<AppPinInput> {
      static const double _boxWidthRatio = 0.16;
      static const double _gapRatio = 0.04;
      static const double _heightRatio = 1.16;
      static const double _fontSize = 24;
      static const double _radius = 16;

  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      widget.length,
      (_) => widget.obscure ? _MaskedController() : TextEditingController(),
      );
    _focusNodes = List.generate(widget.length, (_) => FocusNode());

    for (int i= 0; i< widget.length; i++){
      _focusNodes[i].addListener((){
        if (_focusNodes[i].hasFocus){
          _controllers[i].selection = TextSelection(
            baseOffset: 0, 
            extentOffset: _controllers[i].text.length);
        }
      });
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _onBoxChanged(String value, int index) {
  if (value.isNotEmpty && index < widget.length - 1) {
    _focusNodes[index + 1].requestFocus();
  }
  widget.onChanged(_controllers.map((c) => c.text).join());
}

  KeyEventResult _onKey(KeyEvent event, int index) {
    final isBackspace = event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.backspace;

    if (isBackspace && _controllers[index].text.isEmpty && index > 0) {
      _controllers[index - 1].clear();
      _focusNodes[index - 1].requestFocus();
      widget.onChanged(_controllers.map((c) => c.text).join());
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

     OutlineInputBorder _border(Color color, [double width = 1.5]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(_radius),
      borderSide: BorderSide(color: color, width: width),
    );
  }

     @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final boxWidth = constraints.maxWidth * _boxWidthRatio;
            final boxHeight = boxWidth * _heightRatio;
            final gap = constraints.maxWidth * _gapRatio;

            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int i = 0; i < widget.length; i++) ...[
                  SizedBox(
                    width: boxWidth,
                    height: boxHeight,
                    child: Focus(
                      onKeyEvent: (node, event) => _onKey(event, i),
                      child: TextField(
                        controller: _controllers[i],
                        focusNode: _focusNodes[i],
                        obscureText: false,
                        enableSuggestions: false,
                        enableIMEPersonalizedLearning: false,
                        autocorrect: false,
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        maxLength: 1,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        style: const TextStyle(
                          fontSize: _fontSize,
                          fontWeight: FontWeight.w600,
                          height: 1,
                          color: AppColors.dark,
                        ),
                        onChanged: (value) => _onBoxChanged(value, i),
                        decoration: InputDecoration(
                          counterText: '',
                          filled: true,
                          fillColor: AppColors.fieldFill,
                          contentPadding: EdgeInsets.symmetric(
                            vertical: (boxHeight - _fontSize) / 2,
                          ),
                          enabledBorder: _border(AppColors.border),
                          focusedBorder: _border(AppColors.primary),
                        ),
                      ),
                    ),
                  ),
                  if (i < widget.length - 1) SizedBox(width: gap),
                ],
              ],
            );
          },
        ),
        if (widget.errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              widget.errorText!,
              style: AppTextStyles.error.copyWith(color: AppColors.error),
            ),
          ),
      ],
    );
  }
}
   class _MaskedController extends TextEditingController {
  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    return TextSpan(style: style, text: '•' * text.length);
  }
}