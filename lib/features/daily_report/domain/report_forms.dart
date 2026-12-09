import 'package:getlead_hq/features/daily_report/domain/entities/report_step.dart';

/// The daily report questions for each role, copied from the web's `STEPS`
/// so a report from the app is saved with the same `report_data` keys.
///
/// When the web changes `STEPS`, change this file too.
abstract final class ReportForms {
  static const String fallbackRole = 'admin';

  static const _count = 'Count';
  static const _amount = 'Amount ₹';

  static ReportInput _whole(String key, String label) =>
      ReportInput(key, ReportInputKind.whole, label: label);

  static ReportInput _money(String key) =>
      ReportInput(key, ReportInputKind.decimal, label: _amount);

  static final Map<String, List<ReportStep>> byRole = {
    'sales_rep': [
      ReportStep.number('calls_made', '📞', 'How many calls did you make today?'),
      ReportStep.number('calls_connected', '📱', 'How many calls connected?'),
      ReportStep.pair(
        'demos',
        '🎯',
        'Demos scheduled / completed?',
        _whole('demos_scheduled', 'Scheduled'),
        _whole('demos_completed', 'Completed'),
      ),
      ReportStep.number('trials', '🆕', 'Trials activated today?'),
      ReportStep.pair(
        'payments',
        '💰',
        'Payments closed? Total amount?',
        _whole('payments_closed', _count),
        _money('payments_amount'),
      ),
      ReportStep.number('onboarding_done', '🚀', 'How Many Onboarding Done?'),
      ReportStep.text('hot_leads', '🔥', 'Any hot leads to follow up?', optional: true),
      ReportStep.text('notes', '📝', 'Any blockers or notes?', optional: true),
    ],
    'secretary': [
      ReportStep.list('payments', '💰', 'Payments received today?', const [
        ReportInput('customer', ReportInputKind.shortText, label: 'Customer'),
        ReportInput('amount', ReportInputKind.decimal, label: _amount),
        ReportInput('type', ReportInputKind.choice, label: 'Type', options: ['new', 'renewal']),
      ]),
      ReportStep.number('tickets_handled', '🎫', 'Support tickets handled?'),
      ReportStep.number('license_updates', '📋', 'License updates done?'),
      ReportStep.number('followups', '✅', 'Follow-ups completed?'),
      ReportStep.text('notes', '📝', 'Any notes?', optional: true),
    ],
    'support': [
      ReportStep.number('tickets_handled', '🎫', 'Tickets handled today?'),
      ReportStep.number('tickets_resolved', '✅', 'Tickets resolved?'),
      ReportStep.number(
        'avg_response_time',
        '⏱️',
        'Average response time (minutes)?',
        decimal: true,
      ),
      ReportStep.pair(
        'escalations',
        '⚠️',
        'Any escalations?',
        _whole('escalation_count', _count),
        const ReportInput('escalation_details', ReportInputKind.longText, label: 'Details'),
      ),
      ReportStep.text('notes', '📝', 'Notes?', optional: true),
    ],
    'hr': [
      ReportStep.text(
        'attendance',
        '👥',
        'Attendance summary?',
        hint: 'Present / Absent / On Leave',
      ),
      ReportStep.number('leave_requests', '📋', 'Leave requests processed?'),
      ReportStep.number('interviews', '🤝', 'Interviews conducted?'),
      ReportStep.text('issues', '⚠️', 'Issues or grievances?', optional: true),
      ReportStep.text('notes', '📝', 'Notes?', optional: true),
    ],
    'finance': [
      ReportStep.number('invoices', '📄', 'Invoices processed?'),
      ReportStep.pair(
        'collected',
        '💰',
        'Payments collected? Total ₹?',
        _whole('collected_count', _count),
        _money('collected_amount'),
      ),
      ReportStep.pair(
        'pending',
        '⏳',
        'Payments pending? Total ₹?',
        _whole('pending_count', _count),
        _money('pending_amount'),
      ),
      ReportStep.pair(
        'expenses',
        '💸',
        'Expenses logged? Total ₹?',
        _whole('expenses_count', _count),
        _money('expenses_amount'),
      ),
      ReportStep.text('notes', '📝', 'Notes?', optional: true),
    ],
    'developer': [
      ReportStep.text('tasks', '✅', 'Tasks completed today?', hint: 'List your tasks...'),
      ReportStep.number('commits', '🔀', 'PRs / commits pushed?'),
      ReportStep.number('bugs_fixed', '🐛', 'Bugs fixed?'),
      ReportStep.text('blockers', '🚧', 'Any blockers?', optional: true),
      ReportStep.text('notes', '📝', 'Notes?', optional: true),
    ],
    'tester': [
      ReportStep.number('test_cases', '🧪', 'Test cases executed?'),
      ReportStep.number('bugs_found', '🐛', 'Bugs found?'),
      ReportStep.number('bugs_verified', '✅', 'Bugs verified/closed?'),
      ReportStep.text('blockers', '🚧', 'Any blockers?', optional: true),
      ReportStep.text('notes', '📝', 'Notes?', optional: true),
    ],
    'admin': [
      ReportStep.text('tasks', '✅', 'Key tasks completed today?'),
      ReportStep.text('decisions', '🎯', 'Key decisions made?', optional: true),
      ReportStep.text('notes', '📝', 'Notes?', optional: true),
    ],
  };

  /// The questions for a staff role ("sales_rep", "hr"...). A role the web
  /// has no list for (e.g. "junior_flutter_developer") gets the admin form
  /// (key tasks, decisions, notes): agreed for now, may change later.
  static List<ReportStep> forRole(String role) =>
      byRole[role.trim().toLowerCase()] ?? byRole[fallbackRole]!;

  /// The questions to show a submitted report with. Rows from
  /// `/reports/my` carry no role, so the questions are picked by the keys
  /// the report holds: [role]'s own form when it matches, otherwise the
  /// form that matches more keys ("notes" is in every form, so one shared
  /// key does not decide it).
  static List<ReportStep> forReport(Map<String, dynamic> data, {String role = ''}) {
    int matches(List<ReportStep> steps) =>
        steps.expand((s) => s.dataKeys).where(data.containsKey).length;

    var best = forRole(role);
    var bestCount = matches(best);
    for (final steps in byRole.values) {
      final count = matches(steps);
      if (count > bestCount) {
        best = steps;
        bestCount = count;
      }
    }
    return best;
  }

  /// `report_data` from the typed answers, with the web's keys:
  /// - numbers are sent as numbers, and left out when empty;
  /// - text is trimmed and always sent (an empty answer is "");
  /// - a list sends only the rows that have something in them.
  ///
  /// [values] holds each answer box by its input key; [rows] holds each
  /// list question's rows (column key → text) by the question key.
  static Map<String, dynamic> buildData(
    List<ReportStep> steps, {
    Map<String, String> values = const {},
    Map<String, List<Map<String, String>>> rows = const {},
  }) {
    final data = <String, dynamic>{};
    for (final step in steps) {
      if (step.kind == ReportStepKind.list) {
        data[step.key] = [
          for (final row in rows[step.key] ?? const <Map<String, String>>[])
            if (_hasAnswer(step, row))
              {
                for (final column in step.inputs)
                  if (_value(column, row[column.key]) case final value?) column.key: value,
              },
        ];
        continue;
      }
      for (final input in step.inputs) {
        final value = _value(input, values[input.key]);
        if (value != null) data[input.key] = value;
      }
    }
    return data;
  }

  /// A row counts when a typed box has text; a choice alone (it always
  /// has a value) does not make an empty row.
  static bool _hasAnswer(ReportStep step, Map<String, String> row) => step.inputs.any(
    (column) => column.kind != ReportInputKind.choice && (row[column.key]?.trim() ?? '').isNotEmpty,
  );

  static Object? _value(ReportInput input, String? raw) {
    final text = raw?.trim() ?? '';
    return switch (input.kind) {
      ReportInputKind.whole => int.tryParse(text),
      ReportInputKind.decimal => num.tryParse(text),
      _ => text,
    };
  }
}
