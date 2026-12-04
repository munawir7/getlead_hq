import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/widgets/app_dropdown.dart';

import '../../domain/entities/report_step.dart';

/// One row of a list question (for example one payment): a text box per
/// typed column and the picked value per choice column.
class ReportListRow {
  final Map<String, TextEditingController> boxes;
  final Map<String, String> choices;

  ReportListRow(List<ReportInput> columns)
      : boxes = {
          for (final c in columns)
            if (c.kind != ReportInputKind.choice) c.key: TextEditingController(),
        },
        choices = {
          for (final c in columns)
            if (c.kind == ReportInputKind.choice && c.options.isNotEmpty) c.key: c.options.first,
        };

  Map<String, String> get values => {
        for (final e in boxes.entries) e.key: e.value.text,
        ...choices,
      };

  void dispose() {
    for (final box in boxes.values) {
      box.dispose();
    }
  }
}

/// The answer area of one report question: a text area, a number box, two
/// boxes side by side, or a list of rows with "Add another".
class ReportStepAnswer extends StatelessWidget {
  final ReportStep step;

  /// The text box for an input key (single and pair questions).
  final TextEditingController Function(String key) controllerFor;

  /// The rows of a list question.
  final List<ReportListRow> rows;
  final VoidCallback onAddRow;
  final ValueChanged<int> onRemoveRow;
  final void Function(int row, String key, String value) onChoice;
  final bool enabled;

  const ReportStepAnswer({
    super.key,
    required this.step,
    required this.controllerFor,
    required this.enabled,
    this.rows = const [],
    required this.onAddRow,
    required this.onRemoveRow,
    required this.onChoice,
  });

  @override
  Widget build(BuildContext context) {
    switch (step.kind) {
      case ReportStepKind.single:
        final input = step.inputs.single;
        return _AnswerBox(
          input: input,
          controller: controllerFor(input.key),
          enabled: enabled,
          hint: step.hint,
          autofocus: true,
        );
      case ReportStepKind.pair:
        final boxes = [
          for (final (i, input) in step.inputs.indexed)
            _AnswerBox(
              input: input,
              controller: controllerFor(input.key),
              enabled: enabled,
              autofocus: i == 0,
            ),
        ];
        // Two numbers fit side by side; a number + details stack.
        if (step.inputs.every((input) => input.isNumber)) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: boxes[0]),
              AppGap.w8,
              Expanded(child: boxes[1]),
            ],
          );
        }
        return Column(children: [boxes[0], AppGap.h12, boxes[1]]);
      case ReportStepKind.list:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, row) in rows.indexed) ...[
              _ListRowCard(
                columns: step.inputs,
                row: row,
                enabled: enabled,
                onChoice: (key, value) => onChoice(i, key, value),
                onRemove: rows.length > 1 ? () => onRemoveRow(i) : null,
              ),
              AppGap.h12,
            ],
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: enabled ? onAddRow : null,
                icon: const Icon(Icons.add),
                label: const Text(AppStrings.addAnotherRow),
              ),
            ),
          ],
        );
    }
  }
}

class _ListRowCard extends StatelessWidget {
  final List<ReportInput> columns;
  final ReportListRow row;
  final bool enabled;
  final void Function(String key, String value) onChoice;
  final VoidCallback? onRemove;

  const _ListRowCard({
    required this.columns,
    required this.row,
    required this.enabled,
    required this.onChoice,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.fieldFill,
        borderRadius: BorderRadius.circular(AppSizes.rowRadius),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final column in columns) ...[
            if (column.kind == ReportInputKind.choice)
              AppDropdown<String>(
                label: column.label,
                uppercaseLabel: false,
                fillColor: AppColors.white,
                value: row.choices[column.key] ?? '',
                items: {for (final option in column.options) option: formatChoice(option)},
                onChanged: enabled ? (value) => onChoice(column.key, value) : null,
              )
            else
              _AnswerBox(input: column, controller: row.boxes[column.key]!, enabled: enabled),
            AppGap.h12,
          ],
          if (onRemove != null)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: enabled ? onRemove : null,
                style: TextButton.styleFrom(foregroundColor: AppColors.error),
                icon: const Icon(Icons.delete_outline),
                label: const Text(AppStrings.removeRow),
              ),
            ),
        ],
      ),
    );
  }
}

/// "renewal" → "Renewal".
String formatChoice(String option) =>
    option.isEmpty ? option : option[0].toUpperCase() + option.substring(1);

/// One text or number box, with its label when it has one.
class _AnswerBox extends StatelessWidget {
  final ReportInput input;
  final TextEditingController controller;
  final bool enabled;
  final String hint;
  final bool autofocus;

  const _AnswerBox({
    required this.input,
    required this.controller,
    required this.enabled,
    this.hint = '',
    this.autofocus = false,
  });

  static OutlineInputBorder _border(Color color, [double width = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppSizes.rowRadius),
        borderSide: BorderSide(color: color, width: width),
      );

  static final _decimal = FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}'));

  @override
  Widget build(BuildContext context) {
    final isLong = input.kind == ReportInputKind.longText;

    final field = TextField(
      controller: controller,
      enabled: enabled,
      autofocus: autofocus,
      minLines: isLong ? 5 : 1,
      maxLines: isLong ? 10 : 1,
      keyboardType: switch (input.kind) {
        ReportInputKind.whole => TextInputType.number,
        ReportInputKind.decimal => const TextInputType.numberWithOptions(decimal: true),
        ReportInputKind.longText => TextInputType.multiline,
        _ => TextInputType.text,
      },
      inputFormatters: switch (input.kind) {
        ReportInputKind.whole => [FilteringTextInputFormatter.digitsOnly],
        ReportInputKind.decimal => [_decimal],
        _ => null,
      },
      textCapitalization: input.isNumber ? TextCapitalization.none : TextCapitalization.sentences,
      style: AppTextStyles.body,
      decoration: InputDecoration(
        hintText: hint.isNotEmpty ? hint : (input.isNumber ? '0' : AppStrings.typeHere),
        hintStyle: AppTextStyles.bodyMuted,
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.all(16),
        enabledBorder: _border(AppColors.border),
        disabledBorder: _border(AppColors.border),
        focusedBorder: _border(AppColors.primary, 1.5),
      ),
    );

    if (input.label.isEmpty) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(input.label, style: AppTextStyles.fieldLabel),
        AppGap.h8,
        field,
      ],
    );
  }
}
