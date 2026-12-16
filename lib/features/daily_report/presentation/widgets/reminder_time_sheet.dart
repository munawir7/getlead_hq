import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_sizes.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/theme/app_text_styles.dart';
import 'package:getlead_hq/core/widgets/app_button.dart';
import 'package:getlead_hq/features/reminders/domain/entities/reminder_time.dart';

/// Bottom sheet for choosing the daily report reminder time:
///
///   Reminder time                      ✕
///   Between 12:00 PM and 6:30 PM
///             5:30 PM
///   [ hour | minute | AM/PM wheel ]
///   (5:00 PM) (5:30 PM) (6:00 PM) (6:15 PM)
///   [ Cancel ]        [ Save ]
///
/// The wheel stays between 12:00 PM and 6:30 PM; other times cannot be chosen.
/// Returns the chosen time, or null when cancelled.
class ReminderTimeSheet extends StatefulWidget {
  /// Minutes on the wheel move in 5-minute steps.
  static const int minuteStep = 5;

  /// Quick picks under the wheel.
  static const List<ReminderTime> presets = [
    ReminderTime(17, 0),
    ReminderTime(17, 30),
    ReminderTime(18, 0),
    ReminderTime(18, 15),
  ];

  final ReminderTime initial;

  const ReminderTimeSheet({super.key, required this.initial});

  static Future<ReminderTime?> show(BuildContext context, ReminderTime initial) {
    return showModalBottomSheet<ReminderTime>(
      context: context,
      backgroundColor: AppColors.white,
      showDragHandle: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSizes.radius + 6)),
      ),
      builder: (_) => ReminderTimeSheet(initial: initial),
    );
  }

  @override
  State<ReminderTimeSheet> createState() => _ReminderTimeSheetState();
}

class _ReminderTimeSheetState extends State<ReminderTimeSheet> {
  static const double _wheelHeight = 160;

  // Any fixed day: only the time of day matters.
  static final DateTime _day = DateTime(2000);

  late ReminderTime _time = _onStep(widget.initial);

  /// Key changes when a quick pick is tapped, so the wheel jumps to it.
  int _wheelKey = 0;

  /// The wheel shows 5-minute steps: round an older odd minute down.
  static ReminderTime _onStep(ReminderTime t) =>
      ReminderTime(t.hour, t.minute - t.minute % ReminderTimeSheet.minuteStep);

  DateTime _asDate(ReminderTime t) => DateTime(_day.year, _day.month, _day.day, t.hour, t.minute);

  String _format(ReminderTime t) => TimeOfDay(hour: t.hour, minute: t.minute).format(context);

  void _choose(ReminderTime t) => setState(() {
    _time = t;
    _wheelKey++;
  });

  @override
  Widget build(BuildContext context) {
    const side = AppSizes.pagePadding;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Scrolls on small phones / large text (the wheel keeps its own
          // swipes); Cancel / Save below always stay in view.
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: side),
              child: _content(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(side, AppSpacing.s16, side, side),
            child: Row(
              children: [
                Expanded(
                  child: AppSecondaryButton(
                    label: AppStrings.cancel,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                AppGap.w12,
                Expanded(
                  child: AppButton(
                    label: AppStrings.save,
                    backgroundColor: AppColors.primary,
                    onPressed: () => Navigator.of(context).pop(_time),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _content() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(AppStrings.reminderSheetTitle, style: AppTextStyles.sectionTitle),
        AppGap.h4,
        const Text(AppStrings.reminderSheetSubtitle, style: AppTextStyles.bodyMuted),
        AppGap.h16,
        // The chosen time, large, so it reads at a glance.
        Container(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
          decoration: BoxDecoration(
            color: AppColors.mutedSurface,
            borderRadius: BorderRadius.circular(AppSizes.rowRadius),
          ),
          child: Text(
            _format(_time),
            textAlign: TextAlign.center,
            style: AppTextStyles.pageTitle.copyWith(color: AppColors.primary),
          ),
        ),
        AppGap.h8,
        SizedBox(
          height: _wheelHeight,
          child: CupertinoTheme(
            data: const CupertinoThemeData(
              textTheme: CupertinoTextThemeData(dateTimePickerTextStyle: AppTextStyles.timeWheel),
            ),
            child: CupertinoDatePicker(
              key: ValueKey(_wheelKey),
              mode: CupertinoDatePickerMode.time,
              initialDateTime: _asDate(_time),
              minuteInterval: ReminderTimeSheet.minuteStep,
              // From noon until the portal closes at 6:30 PM.
              minimumDate: _asDate(ReminderTime.earliest),
              maximumDate: _asDate(ReminderTime.portalCutoff),
              onDateTimeChanged: (d) => setState(() => _time = ReminderTime(d.hour, d.minute)),
            ),
          ),
        ),
        AppGap.h12,
        const Text(AppStrings.reminderQuickPicks, style: AppTextStyles.fieldLabel),
        AppGap.h8,
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final preset in ReminderTimeSheet.presets)
              ChoiceChip(
                label: Text(_format(preset)),
                selected: preset == _time,
                onSelected: (_) => _choose(preset),
                showCheckmark: false,
                selectedColor: AppColors.primary,
                backgroundColor: AppColors.white,
                side: BorderSide(color: preset == _time ? AppColors.primary : AppColors.border),
                labelStyle: preset == _time
                    ? AppTextStyles.chipLabelSelected
                    : AppTextStyles.chipLabel,
              ),
          ],
        ),
      ],
    );
  }
}
