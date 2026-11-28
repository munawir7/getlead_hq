import 'package:flutter/material.dart';
import 'package:getlead_hq/features/tasks/presentation/providers/task_detail_provider.dart';
import 'package:provider/provider.dart';

import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/widgets/app_button.dart';


  class AddCommentBox extends StatefulWidget {
    final int taskId;

    const AddCommentBox({super.key, required this.taskId});

    @override
    State<AddCommentBox> createState() => _AddCommentBoxState();

  }
  class _AddCommentBoxState extends State<AddCommentBox> {
    final _controller = TextEditingController();

    @override  
    void dispose() {
      _controller.dispose();
      super.dispose();
    }

    Future<void> _post() async{
      final text = _controller.text.trim();
      if (text.isEmpty) return;

      final ok = await context
          .read<TaskDetailProvider>()
          .addComment(widget.taskId, text);
      if (!mounted) return;

      if (ok) {
        _controller.clear();
        FocusScope.of(context).unfocus();
      }

      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          backgroundColor: ok ? AppColors.completedBg : AppColors.overdueBg,

          content: Text(
          ok
              ? 'Comment posted'
              : context.read<TaskDetailProvider>().actionError ??
                  'Could not post comment. Please try again.',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: ok ? AppColors.completedText: AppColors.overdueText,
          ),
        ))
      );
    }

    @override  
    Widget build(BuildContext context) {
      final isPosting = 
          context.select<TaskDetailProvider, bool>((p)=> p.isPosting);

        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                enabled: !isPosting,
                minLines: 3,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Add a comment...',
                  filled: true,
                  fillColor: AppColors.fieldFill,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.border)
                  ),focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.primary),
                    ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 88,
              child: AppButton(
                label: 'Post',
                isLoading: isPosting,
                backgroundColor: AppColors.primary,
                onPressed: _post,
                ),
              ),
          ],
        );
    }
  }