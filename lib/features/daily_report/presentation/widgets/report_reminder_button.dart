import 'package:flutter/material.dart';
import 'package:getlead_hq/core/constants/app_colors.dart';
import 'package:getlead_hq/core/constants/app_strings.dart';
import 'package:getlead_hq/core/widgets/app_snack_bar.dart';
import 'package:getlead_hq/features/daily_report/presentation/widgets/reminder_time_sheet.dart';
import 'package:getlead_hq/features/reminders/domain/entities/reminder_time.dart';
import 'package:getlead_hq/features/reminders/presentation/report_reminder_controller.dart';

/// Bell icon in the top bar, next to the staff initials. Tapping it opens
/// the reminder time picker; long-press says the current time.
///
/// The time is always set (default 5:30 PM): the picker changes it, and
/// cancelling keeps the old time. The picker only offers 12:00 PM to 6:30 PM. Hidden
/// where reminders are not available (screens in tests).
class ReportReminderButton extends StatefulWidget {
  const ReportReminderButton({super.key});

  @override
  State<ReportReminderButton> createState() => _ReportReminderButtonState();
}

class _ReportReminderButtonState extends State<ReportReminderButton> {
  ReportReminderController? _controller;
  ReminderTime? _time;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _controller = ReportReminderController.maybeOf(context);
    _load();
  }

  Future<void> _load() async {
    final time = await _controller?.readTime();
    if (mounted && time != null) setState(() => _time = time);
  }

  String _format(ReminderTime time) =>
      TimeOfDay(hour: time.hour, minute: time.minute).format(context);

  Future<void> _change() async {
    final controller = _controller;
    final current = _time;
    if (controller == null || current == null || _saving) return;

    final time = await ReminderTimeSheet.show(context, current);
    if (time == null || !mounted) return; // cancelled: keep the old time

    // The wheel stays within 12:00 PM - 6:30 PM; this is a second safety net.
    if (!time.isAllowed) {
      AppSnackBar.show(context, AppStrings.reminderNotAllowed, isError: true);
      return;
    }
    setState(() {
      _time = time;
      _saving = true;
    });
    await controller.setTime(time);
    if (!mounted) return;
    setState(() => _saving = false);
    AppSnackBar.show(context, AppStrings.reminderSetTo(_format(time)));
  }

  @override
  Widget build(BuildContext context) {
    final time = _time;
    if (_controller == null || time == null) return const SizedBox.shrink();

    return IconButton(
      onPressed: _saving ? null : _change,
      tooltip: AppStrings.reminderTooltip(_format(time)),
      icon: const Icon(Icons.notifications_none_rounded, color: AppColors.dark),
    );
  }
}
