import 'package:getlead_hq/features/daily_report/domain/entities/report_step.dart';
import 'package:getlead_hq/features/daily_report/domain/report_forms.dart';

/// One question of a submitted report with its answer as text
/// ('' when it was not answered).
class ReportAnswer {
  final String emoji;
  final String title;
  final String text;

  const ReportAnswer({required this.emoji, required this.title, required this.text});
}

/// Turns a submitted report's `report_data` into questions and answers.
abstract final class ReportAnswers {
  /// Emoji for answers saved under a key the form does not know.
  static const String extraEmoji = '📝';

  /// Every question of the report's form with its answer, then the answers
  /// saved under keys the form does not know (so nothing is hidden).
  /// [role] picks the form when the keys do not decide it.
  static List<ReportAnswer> of(Map<String, dynamic> data, {String role = ''}) {
    final steps = ReportForms.forReport(data, role: role);
    final known = steps.expand((s) => s.dataKeys).toSet();
    return [
      for (final step in steps)
        ReportAnswer(emoji: step.emoji, title: step.question, text: answerText(step, data)),
      for (final key in data.keys)
        if (!known.contains(key) && _text(data[key]).isNotEmpty)
          ReportAnswer(emoji: extraEmoji, title: _keyTitle(key), text: _text(data[key])),
    ];
  }

  /// The answer to [step] as text ('' when not answered):
  /// - a pair: "Scheduled: 3" and "Completed: 2" on separate lines;
  /// - a list: one line per row, "Customer · ₹ 1500 · Renewal".
  static String answerText(ReportStep step, Map<String, dynamic> data) {
    switch (step.kind) {
      case ReportStepKind.single:
        return _text(data[step.key]);
      case ReportStepKind.pair:
        return [
          for (final input in step.inputs)
            if (_text(data[input.key]) case final value when value.isNotEmpty)
              '${input.label}: $value',
        ].join('\n');
      case ReportStepKind.list:
        final rows = data[step.key];
        if (rows is! List) return _text(rows);
        return [
          for (final row in rows.whereType<Map>())
            [
              for (final column in step.inputs)
                if (_text(row[column.key]) case final value when value.isNotEmpty)
                  switch (column.kind) {
                    ReportInputKind.choice => formatChoice(value),
                    ReportInputKind.decimal when column.label.contains('₹') => '₹ $value',
                    _ => value,
                  },
            ].join('  ·  '),
        ].where((line) => line.isNotEmpty).join('\n');
    }
  }

  /// A saved value as text: 7.0 → "7", lists one per line.
  static String _text(Object? value) => switch (value) {
    null => '',
    final double v when v == v.roundToDouble() => v.toInt().toString(),
    final List v => v.map(_text).where((t) => t.isNotEmpty).join('\n'),
    final Map v => v.values.map(_text).where((t) => t.isNotEmpty).join('  ·  '),
    _ => value.toString().trim(),
  };

  /// "hot_leads" → "Hot leads".
  static String _keyTitle(String key) {
    final words = key.replaceAll('_', ' ').trim();
    return words.isEmpty ? key : words[0].toUpperCase() + words.substring(1);
  }
}

/// A choice value as shown: "renewal" → "Renewal".
String formatChoice(String option) =>
    option.isEmpty ? option : option[0].toUpperCase() + option.substring(1);
