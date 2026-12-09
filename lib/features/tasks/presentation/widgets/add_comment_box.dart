import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/widgets/app_button.dart';
import 'package:getlead_hq/core/widgets/app_snack_bar.dart';
import 'package:getlead_hq/features/tasks/presentation/providers/task_detail_provider.dart';
import 'package:provider/provider.dart';

/// Full-width comment box with the "Post" button right-aligned below it.
class AddCommentBox extends StatefulWidget {
  final int taskId;

  const AddCommentBox({super.key, required this.taskId});

  @override
  State<AddCommentBox> createState() => _AddCommentBoxState();
}

class _AddCommentBoxState extends State<AddCommentBox> {
  static const double _postButtonWidth = 88;
  static const double _boxRadius = 10;

  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _post() async {
    final provider = context.read<TaskDetailProvider>();
    final text = _controller.text;
    if (!provider.canPost(text)) return;

    final ok = await provider.addComment(widget.taskId, text);
    if (!mounted) return;

    if (ok) {
      _controller.clear();
      FocusScope.of(context).unfocus();
    }

    AppSnackBar.show(
      context,
      ok ? AppStrings.commentPosted : provider.actionError ?? AppStrings.commentPostFailed,
      isError: !ok,
    );
  }

  static OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(_boxRadius),
    borderSide: BorderSide(color: color),
  );

  @override
  Widget build(BuildContext context) {
    final isPosting = context.select<TaskDetailProvider, bool>((p) => p.isPosting);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          enabled: !isPosting,
          minLines: 3,
          maxLines: 5,
          style: AppTextStyles.readable,
          decoration: InputDecoration(
            hintText: AppStrings.addCommentHint,
            filled: true,
            fillColor: AppColors.inputFill,
            border: _border(AppColors.border),
            enabledBorder: _border(AppColors.border),
            focusedBorder: _border(AppColors.primary),
          ),
        ),
        AppGap.h8,
        Align(
          alignment: Alignment.centerRight,
          child: SizedBox(
            width: _postButtonWidth,
            child: AppButton(
              label: AppStrings.post,
              isLoading: isPosting,
              backgroundColor: AppColors.primary,
              onPressed: _post,
            ),
          ),
        ),
      ],
    );
  }
}
